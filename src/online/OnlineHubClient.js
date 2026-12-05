import { fetchWithTimeout } from "../account/AccountManager.js";
import { normalizeAppearance } from "../character/CharacterSpriteBuilder.js";
import { getWorkerApiUrl, getWorkerWsUrl } from "../config/workerConfig.js";

/**
 * Kết nối Online Thời Gian Thực qua Cloudflare Workers + Durable Objects (`WorldRoomDO`):
 * - Hiện diện người chơi cùng bản đồ (~10 Hz khi di chuyển, nội suy 60 FPS).
 * - Đánh chung Boss & quái (máu chia sẻ theo khu, đồng bộ sát thương & thưởng khi hạ).
 * - Thách đấu PvP Lôi Đài thời gian thực.
 * - Kênh Truyền Âm Thế Giới & Bảng Xếp Hạng Thiên Kiêu (D1 SQLite).
 */
export class OnlineHubClient {
  constructor({ account }) {
    this.account = account;
    this.remotePlayers = new Map();
    this.leaderboard = [];
    this.messages = [];
    this.onlineCount = 1;
    this.wsStatus = "offline"; // "offline" | "connecting" | "connected"
    this.activeMapId = "ta_gia_trai";
    this.pendingPvpInvite = null;
    this.activePvpMatch = null;
    this.listeners = new Set();
    this.eventListeners = new Set();

    this._ws = null;
    this._reconnectTimer = null;
    this._moveSendTimer = 0;
    this._heartbeatTimer = 0;
    this._rankPollTimer = 0;
    this._lastSentSig = "";
    this._lastPlayerRef = null;
    this._lastWorldRef = null;
  }

  onChange(fn) {
    this.listeners.add(fn);
    return () => this.listeners.delete(fn);
  }

  onEvent(fn) {
    this.eventListeners.add(fn);
    return () => this.eventListeners.delete(fn);
  }

  _emit() {
    for (const fn of this.listeners) fn(this);
  }

  _emitEvent(ev) {
    for (const fn of this.eventListeners) fn(ev);
  }

  getMyCharKey() {
    if (this.account.isLoggedIn() && this.account.activeSlotIndex !== null) {
      return `${this.account.session.user.id}:${this.account.activeSlotIndex}`;
    }
    const ch = this.account.getActiveCharacter();
    return ch?.id ? `local:${ch.id}` : null;
  }

  isRealtimeConnected() {
    return Boolean(this._ws && this._ws.readyState === WebSocket.OPEN);
  }

  switchMap(mapId, player = null) {
    const clean = String(mapId || "ta_gia_trai");
    if (clean !== this.activeMapId || !this._ws || this._ws.readyState > WebSocket.OPEN) {
      this.activeMapId = clean;
      this.remotePlayers.clear();
      this.connect(clean, player);
    } else if (player) {
      this._sendPresence(player, clean, true);
    }
  }

  disconnect() {
    clearTimeout(this._reconnectTimer);
    if (this._ws) {
      try {
        this._ws.onclose = null;
        this._ws.close();
      } catch {
        // Ignore
      }
      this._ws = null;
    }
    this.wsStatus = "offline";
    this.remotePlayers.clear();
    this.onlineCount = 1;
    this._emit();
  }

  connect(mapId = this.activeMapId, player = null) {
    const base = getWorkerApiUrl();
    const charKey = this.getMyCharKey();
    if (!base || !charKey || !this.account.isLoggedIn()) {
      this.disconnect();
      return;
    }

    const ch = this.account.getActiveCharacter();
    const wsUrl = getWorkerWsUrl(mapId, {
      charKey,
      name: ch?.name || this.account.profile?.dao_hieu || "Cổ Sư",
      mapId,
    });
    if (!wsUrl) return;

    this.disconnect();
    this.wsStatus = "connecting";
    this._emit();

    try {
      const ws = new WebSocket(wsUrl);
      this._ws = ws;

      ws.onopen = () => {
        if (this._ws !== ws) return;
        this.wsStatus = "connected";
        this._lastSentSig = "";
        if (player || this._lastPlayerRef) {
          this._sendPresence(player || this._lastPlayerRef, mapId, true);
        }
        this.pollAll();
        this._emit();
      };

      ws.onmessage = (evt) => {
        if (this._ws !== ws) return;
        let msg;
        try {
          msg = JSON.parse(evt.data);
        } catch {
          return;
        }
        this._handleWsMessage(msg);
      };

      ws.onclose = () => {
        if (this._ws !== ws) return;
        this._ws = null;
        this.wsStatus = "offline";
        this._emit();
        if (this.account.isLoggedIn() && getWorkerApiUrl()) {
          clearTimeout(this._reconnectTimer);
          this._reconnectTimer = setTimeout(() => {
            this.connect(this.activeMapId, this._lastPlayerRef);
          }, 3000);
        }
      };

      ws.onerror = () => {
        // onclose handles reconnect cleanly
      };
    } catch {
      this.wsStatus = "offline";
      this._emit();
    }
  }

  _upsertRemotePlayer(p) {
    if (!p || !p.charKey || p.charKey === this.getMyCharKey()) return;
    const prev = this.remotePlayers.get(p.charKey);
    if (prev) {
      prev.name = p.name || prev.name;
      prev.scene = p.scene || prev.scene;
      prev.targetX = Number(p.x ?? prev.targetX);
      prev.targetY = Number(p.y ?? prev.targetY);
      prev.facing = Number(p.facing ?? prev.facing);
      prev.moving = Boolean(p.moving);
      prev.animState = p.animState || (p.moving ? "run" : "idle");
      prev.hp = Number(p.hp ?? prev.hp ?? 100);
      prev.maxHp = Number(p.maxHp ?? prev.maxHp ?? 100);
      prev.realm_level = p.realm_level ?? prev.realm_level ?? 1;
      prev.path_name = p.path_name || prev.path_name;
      prev.path_color = p.path_color || prev.path_color;
      if (p.appearance) prev.appearance = normalizeAppearance(p.appearance);
    } else {
      this.remotePlayers.set(p.charKey, {
        char_key: p.charKey,
        name: p.name || "Cổ Sư",
        appearance: normalizeAppearance(p.appearance),
        path_name: p.path_name || "Nguyệt Đạo",
        path_color: p.path_color || "#5ef2d6",
        realm_level: p.realm_level ?? 1,
        scene: p.scene || this.activeMapId,
        x: Number(p.x ?? 640),
        y: Number(p.y ?? 450),
        targetX: Number(p.x ?? 640),
        targetY: Number(p.y ?? 450),
        facing: Number(p.facing ?? 0),
        moving: Boolean(p.moving),
        isWalking: Boolean(p.moving),
        animState: p.animState || "idle",
        hp: Number(p.hp ?? 100),
        maxHp: Number(p.maxHp ?? 100),
        animTime: Math.random() * 2,
      });
    }
    this.onlineCount = Math.max(1, this.remotePlayers.size + 1);
  }

  _handleWsMessage(msg) {
    if (!msg || typeof msg !== "object") return;
    if (msg.type === "room_snapshot") {
      this.remotePlayers.clear();
      for (const p of msg.players || []) this._upsertRemotePlayer(p);
      if (Array.isArray(msg.chat) && msg.chat.length) {
        this.messages = msg.chat;
      }
      this.onlineCount = Math.max(1, this.remotePlayers.size + 1);
      if (Array.isArray(msg.enemies)) {
        for (const e of msg.enemies) this._emitEvent({ type: "boss_sync", ...e });
      }
      this._emit();
    } else if (msg.type === "player_join" || msg.type === "player_state") {
      this._upsertRemotePlayer(msg.player);
      this._emit();
    } else if (msg.type === "player_leave") {
      this.remotePlayers.delete(msg.charKey);
      this.onlineCount = Math.max(1, this.remotePlayers.size + 1);
      this._emit();
    } else if (msg.type === "chat" && msg.entry) {
      this.messages = [...this.messages.slice(-29), msg.entry];
      this._emit();
    } else if (msg.type === "pvp_invite") {
      this.pendingPvpInvite = msg;
      this._emitEvent(msg);
      this._emit();
    } else if (msg.type === "pvp_start") {
      this.pendingPvpInvite = null;
      const myKey = this.getMyCharKey();
      const opp = msg.p1?.charKey === myKey ? msg.p2 : msg.p1;
      this.activePvpMatch = {
        matchId: msg.matchId,
        oppKey: opp?.charKey,
        oppName: opp?.name || "Đối Thủ",
        oppMaxHp: opp?.maxHp || 300,
        oppHp: opp?.maxHp || 300,
      };
      this._emitEvent({ ...msg, opp });
      this._emit();
    } else if (msg.type === "pvp_hit") {
      if (this.activePvpMatch && msg.matchId === this.activePvpMatch.matchId) {
        const myKey = this.getMyCharKey();
        if (msg.targetKey !== myKey) {
          this.activePvpMatch.oppHp = Math.max(
            0,
            msg.fromKey === myKey
              ? Math.min(this.activePvpMatch.oppHp, (msg.targetKey === msg.p1 ? msg.hp1 : msg.hp2) ?? this.activePvpMatch.oppHp - msg.damage)
              : this.activePvpMatch.oppHp
          );
        }
      }
      this._emitEvent(msg);
    } else if (msg.type === "pvp_result") {
      this.activePvpMatch = null;
      this._emitEvent(msg);
      this._emit();
    } else if (
      msg.type === "boss_sync" ||
      msg.type === "boss_killed" ||
      msg.type === "skill_cast" ||
      msg.type === "pvp_status" ||
      msg.type === "pvp_error"
    ) {
      this._emitEvent(msg);
    }
  }

  _sendWs(payload) {
    if (!this.isRealtimeConnected()) return false;
    try {
      this._ws.send(JSON.stringify(payload));
      return true;
    } catch {
      return false;
    }
  }

  _sendPresence(player, sceneId, force = false) {
    if (!this.isRealtimeConnected() || !player) return;
    const ch = this.account.getActiveCharacter();
    const pInfo = player.getPathInfo ? player.getPathInfo() : null;
    const px = Math.round(player.x);
    const py = Math.round(player.y);
    const anim = player.animState || (player.moving ? "run" : "idle");
    const sig = `${sceneId}|${px}|${py}|${anim}|${Math.round(player.hp)}`;
    if (!force && sig === this._lastSentSig) return;
    this._lastSentSig = sig;

    this._sendWs({
      type: "move",
      name: ch?.name || player.characterName || "Cổ Sư",
      scene: sceneId,
      x: px,
      y: py,
      facing: Number((player.facing ?? 0).toFixed(2)),
      moving: Boolean(player.moving),
      animState: anim,
      hp: Math.round(player.hp),
      maxHp: Math.round(player.maxHp),
      realm_level: player.stageLevel ?? 1,
      path_name: pInfo?.name ?? ch?.path_name ?? "Nguyệt Đạo",
      path_color: pInfo?.color ?? ch?.path_color ?? "#5ef2d6",
      appearance: normalizeAppearance(player.appearance),
    });
  }

  tick(dt, { player, world }) {
    this._lastPlayerRef = player;
    this._lastWorldRef = world;

    for (const rp of this.remotePlayers.values()) {
      rp.animTime = (rp.animTime ?? 0) + dt;
      const dx = rp.targetX - rp.x;
      const dy = rp.targetY - rp.y;
      const dist = Math.hypot(dx, dy);
      if (dist > 160) {
        rp.x = rp.targetX;
        rp.y = rp.targetY;
      } else if (dist > 0.8) {
        rp.x += dx * Math.min(1, dt * 10);
        rp.y += dy * Math.min(1, dt * 10);
        rp.facing = Math.atan2(dy, dx);
        rp.isWalking = true;
      } else {
        rp.isWalking = Boolean(rp.moving);
      }
    }

    if (!world || !player) return;

    const targetRoom = world.mode === "world" ? world.currentMapId || "ta_gia_trai" : `inst_${world.mode}`;
    if (this.account.isLoggedIn() && getWorkerApiUrl()) {
      if (targetRoom !== this.activeMapId && !this.activePvpMatch) {
        this.switchMap(targetRoom, player);
      } else if (!this._ws && this.wsStatus === "offline" && !this._reconnectTimer) {
        this.connect(targetRoom, player);
      }
    }

    this._moveSendTimer += dt;
    this._heartbeatTimer += dt;
    this._rankPollTimer += dt;

    if (this._moveSendTimer >= 0.1) {
      this._moveSendTimer = 0;
      if (player.moving || this._heartbeatTimer >= 2.2) {
        this._sendPresence(player, this.activeMapId, this._heartbeatTimer >= 2.2);
        if (this._heartbeatTimer >= 2.2) this._heartbeatTimer = 0;
      }
    }

    if (this._rankPollTimer >= 18) {
      this._rankPollTimer = 0;
      this.pollAll();
    }
  }

  sendSkillCast({ x, y, angle, projStyle, color, label }) {
    this._sendWs({ type: "skill_cast", x, y, angle, projStyle, color, label });
  }

  sendEnemyHit(enemy, damage) {
    if (!enemy || !this.isRealtimeConnected()) return;
    const isBoss =
      enemy.tier === "Bách thú vương" || enemy.tier === "Thiên thú vương" || Boolean(enemy.isInstanceBoss);
    const enemyKey = `${this.activeMapId}:${enemy.spawnerId || enemy.typeId}`;
    this._sendWs({
      type: "enemy_hit",
      enemyKey,
      typeId: enemy.typeId,
      enemyName: enemy.name,
      damage,
      maxHp: enemy.maxHp,
      x: enemy.x,
      y: enemy.y,
      isBoss,
    });
  }

  challengePlayer(targetKey) {
    if (!this.isRealtimeConnected()) {
      throw new Error("Chưa kết nối phòng chơi Cloudflare Workers.");
    }
    this._sendWs({ type: "pvp_challenge", targetKey });
  }

  respondPvpInvite(accept) {
    const inv = this.pendingPvpInvite;
    if (!inv) return;
    this.pendingPvpInvite = null;
    this._sendWs({
      type: accept ? "pvp_accept" : "pvp_decline",
      fromKey: inv.fromKey,
    });
    this._emit();
  }

  sendPvpHit(damage) {
    if (!this.activePvpMatch) return;
    this._sendWs({
      type: "pvp_hit",
      matchId: this.activePvpMatch.matchId,
      damage,
    });
  }

  async pollAll() {
    const base = getWorkerApiUrl();
    if (!base) return;
    try {
      const [rankRes, chatRes] = await Promise.all([
        fetchWithTimeout(`${base}/api/leaderboard`, {}, 4500),
        fetchWithTimeout(`${base}/api/chat`, {}, 4500),
      ]);
      if (rankRes.ok) {
        const d = await rankRes.json();
        if (Array.isArray(d?.leaderboard)) this.leaderboard = d.leaderboard;
      }
      if (chatRes.ok && (!this.isRealtimeConnected() || this.messages.length === 0)) {
        const c = await chatRes.json();
        if (Array.isArray(c?.messages)) this.messages = c.messages;
      }
      this._emit();
    } catch {
      // Offline graceful fallback
    }
  }

  async sendChat(rawMessage) {
    if (!this.account.isLoggedIn()) {
      throw new Error("Hãy đăng nhập tài khoản Online để chat Kênh Thế Giới!");
    }
    const clean = String(rawMessage ?? "").trim().slice(0, 140);
    if (!clean) return;

    this._sendWs({ type: "chat", kind: "chat", message: clean });

    const base = getWorkerApiUrl();
    if (!base) return;
    const ch = this.account.getActiveCharacter();
    const res = await fetchWithTimeout(
      `${base}/api/chat`,
      {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${this.account.session.access_token}`,
        },
        body: JSON.stringify({
          sender_name: ch?.name ?? this.account.profile.dao_hieu ?? "Cổ Sư",
          path_name: ch?.path_name ?? "Tán Tu",
          path_color: ch?.path_color ?? "#5ef2d6",
          kind: "chat",
          message: clean,
        }),
      },
      5000
    );
    if (!res.ok && !this.isRealtimeConnected()) {
      throw new Error(`Không gửi được tin nhắn (${res.status}).`);
    }
  }

  async broadcastFusion(charName, pathInfo, createdGu, isMutation) {
    if (!this.account.isLoggedIn()) return;
    const msg = isMutation
      ? `luyện ra DỊ CỔ [${createdGu.name}] chấn động Vạn Cổ Thành!`
      : `dung hợp Đại Thành [${createdGu.name}] (${createdGu.element})!`;
    this._sendWs({ type: "chat", kind: "fusion", message: msg.slice(0, 140) });
  }
}
