#!/usr/bin/env node
/**
 * Bake toàn bộ tạo hình Pixel-Art nguyên bản từ game web (src/) ra file PNG lossless & manifest.json
 * trong `flutter_app/assets/baked/` để app Flutter + Flame hiển thị 100% chuẩn xác bản web.
 */
import { spawn } from "node:child_process";
import { createServer } from "node:http";
import { existsSync, mkdirSync, readFileSync, statSync, writeFileSync } from "node:fs";
import { extname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = resolve(fileURLToPath(new URL("..", import.meta.url)));
const OUT_DIR = join(ROOT, "flutter_app", "assets", "baked");

const MIME_TYPES = {
  ".html": "text/html; charset=utf-8",
  ".js": "application/javascript; charset=utf-8",
  ".mjs": "application/javascript; charset=utf-8",
  ".json": "application/json; charset=utf-8",
  ".png": "image/png",
  ".css": "text/css; charset=utf-8",
};

function findBrowserExe() {
  const candidates = [
    "C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe",
    "C:\\Program Files (x86)\\Google\\Chrome\\Application\\chrome.exe",
    "C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe",
    "C:\\Program Files\\Microsoft\\Edge\\Application\\msedge.exe",
  ];
  for (const p of candidates) {
    if (existsSync(p)) return p;
  }
  throw new Error("Không tìm thấy Chrome hoặc Edge để chạy bake sprite offline.");
}

const BAKE_HTML = `<!doctype html>
<html>
<head><meta charset="utf-8"><title>Pixel Asset Baker</title></head>
<body>
<pre id="status">Starting...</pre>
<script type="module">
import { WORLD_MAPS, MONSTER_CATALOG } from "/src/world/WorldMaps.js";
import { MapRenderer } from "/src/world/MapRenderer.js";
import { getHerbPlotSprite } from "/src/world/HerbGardenArt.js";
import { createDefaultAppearance, getCharacterSheets, drawCharacterPortrait } from "/src/character/CharacterSpriteBuilder.js";
import { getMonsterSpriteFrames, drawBanLongBossPixelArt } from "/src/combat/MonsterSpriteBuilder.js";
import { getProjectileFrames } from "/src/combat/SkillVfxAndCombos.js";
import { getGuPixelCanvas } from "/src/ui/PixelGuIcons.js";
import { GU_CATALOG } from "/src/data/GuCatalog.js";

const statusEl = document.getElementById("status");
const manifest = { sheets: {}, maps: {} };

async function savePng(relPath, canvas, meta = {}) {
  let targetCanvas = canvas;
  if (typeof canvas.toDataURL !== "function") {
    targetCanvas = document.createElement("canvas");
    targetCanvas.width = canvas.width;
    targetCanvas.height = canvas.height;
    const octx = targetCanvas.getContext("2d");
    octx.imageSmoothingEnabled = false;
    octx.drawImage(canvas, 0, 0);
  }
  const dataUrl = targetCanvas.toDataURL("image/png");
  const base64 = dataUrl.split(",")[1];
  const res = await fetch("/save", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ path: relPath, base64 }),
  });
  if (!res.ok) throw new Error("Save failed: " + relPath);
  manifest.sheets[relPath] = {
    width: canvas.width,
    height: canvas.height,
    frames: meta.frames ?? 1,
    frameWidth: meta.frameWidth ?? canvas.width,
    frameHeight: meta.frameHeight ?? canvas.height,
    fps: meta.fps ?? 8,
    anchorX: meta.anchorX ?? Math.floor((meta.frameWidth ?? canvas.width) / 2),
    anchorY: meta.anchorY ?? (meta.frameHeight ?? canvas.height),
  };
}

function packFrames(framesList, getCanvasFn) {
  if (!framesList || framesList.length === 0) return null;
  const firstC = getCanvasFn(framesList[0]);
  const fw = firstC.width;
  const fh = firstC.height;
  const strip = document.createElement("canvas");
  strip.width = fw * framesList.length;
  strip.height = fh;
  const ctx = strip.getContext("2d");
  ctx.imageSmoothingEnabled = false;
  framesList.forEach((item, idx) => {
    const c = getCanvasFn(item);
    ctx.drawImage(c, idx * fw, 0);
  });
  return {
    strip,
    fw,
    fh,
    count: framesList.length,
    anchorX: framesList[0]?.anchorX ?? Math.floor(fw / 2),
    anchorY: framesList[0]?.anchorY ?? Math.floor(fh * 0.85),
  };
}

function cleanMobileDialog(text) {
  return String(text || "")
    .replace(/\(phím [^)]+\)/gi, "")
    .replace(/\(B\)/g, "")
    .replace(/Nhấn phím [A-Z0-9]+ để/gi, "Chạm nút menu tương ứng để")
    .replace(/nhấn phím [A-Z0-9]+/gi, "chạm nút menu")
    .replace(/bấm F để/gi, "chạm nút Tương Tác để")
    .replace(/nhấn F để/gi, "chạm nút Tương Tác để")
    .replace(/Nhấn Space để/gi, "Chạm nút Lướt để")
    .replace(/  +/g, " ")
    .trim();
}

function mapTargetZone(targetMap) {
  if (targetMap === "ben_thuong") return "loi_dai";
  if (targetMap === "vuc_van_thu" || targetMap === "xich_nham_coc" || targetMap === "vuong_dinh") {
    return "ban_long_bi_canh";
  }
  if (targetMap === "bac_linh" || targetMap === "suong_truc_lam" || targetMap === "hac_thuy_ho") {
    return "hang_thach_nhu";
  }
  if (["hang_ngam_khai_khieu", "ta_gia_trai", "khe_coc", "vu_linh_ha", "hang_thach_nhu"].includes(targetMap)) {
    return targetMap;
  }
  return "ta_gia_trai";
}

function npcAppearanceForId(id, name = "") {
  const key = id || name || "";
  if (key.includes("toc_truong") || key.includes("gia_lao")) {
    return { hairColor: "bach_phat", hairStyle: "hiep_khach", outfitStyle: "truong_bao", outfitColor: "bach_tuyet", trimColor: "vang_dong", headgear: "ngoc_quan" };
  }
  if (key.includes("duoc") || key.includes("cuu_ba")) {
    return { hairColor: "den_huyen", hairStyle: "co_nguyet_phat", outfitStyle: "truong_bao", outfitColor: "thanh_ngoc", trimColor: "ngoc_bich", backItem: "ho_lo" };
  }
  if (key.includes("thuong") || key.includes("cho") || key.includes("do_thach")) {
    return { hairColor: "vang_kim", hairStyle: "kiem_khach", outfitStyle: "doan_y", outfitColor: "hoang_kim", trimColor: "vang_dong", headgear: "dau_lap" };
  }
  if (key.includes("loi_dai") || key.includes("giao_dau")) {
    return { hairColor: "den_huyen", hairStyle: "cuong_ma", outfitStyle: "chien_giap", outfitColor: "huyet_sat", trimColor: "vang_dong", headgear: "kim_co", backItem: "co_kiem" };
  }
  if (key.includes("ve") || key.includes("co_su")) {
    return { hairColor: "xanh_bang", hairStyle: "hiep_khach", outfitStyle: "doan_y", outfitColor: "lam_bang", trimColor: "bac_sang", backItem: "co_kiem" };
  }
  return { hairColor: "den_huyen", hairStyle: "tien_phong", outfitStyle: "truong_bao", outfitColor: "xich_viem", trimColor: "vang_dong" };
}

try {
  // 1. Bake 7 Full Maps & Extract Exact World Metadata
  const mapEntries = [
    ["hang_ngam_khai_khieu", "hang_ngam_khai_khieu"],
    ["ta_gia_trai", "ta_gia_trai"],
    ["khe_coc", "khe_coc"],
    ["vu_linh_ha", "vu_linh_ha"],
    ["hang_thach_nhu", "hang_thach_nhu"],
    ["loi_dai", "ben_thuong"],
    ["ban_long_bi_canh", "vuc_van_thu"],
  ];

  const renderer = new MapRenderer();
  for (const [flutterId, webId] of mapEntries) {
    const mapDef = WORLD_MAPS[webId];
    if (!mapDef) throw new Error("Missing WORLD_MAPS[" + webId + "]");
    statusEl.textContent = "Baking map " + flutterId + " (" + mapDef.width + "x" + mapDef.height + ")...";
    const canvas = document.createElement("canvas");
    canvas.width = mapDef.width;
    canvas.height = mapDef.height;
    const ctx = canvas.getContext("2d");
    ctx.imageSmoothingEnabled = false;

    const staticNodes = (mapDef.gatherNodes ?? []).filter(
      (n) => n.kind !== "herb_plot" && n.kind !== "wild_gu"
    );
    renderer.renderMapBase(ctx, mapDef, 0, staticNodes, [], null, 0);
    const props = renderer.collectDrawableProps(mapDef).sort((a, b) => a.sortY - b.sortY);
    for (const prop of props) {
      renderer.drawSingleProp(ctx, prop, 0);
    }
    renderer.renderMapForeground(ctx, mapDef, 0);

    await savePng("maps/" + flutterId + ".png", canvas, {
      frames: 1,
      frameWidth: mapDef.width,
      frameHeight: mapDef.height,
      anchorX: 0,
      anchorY: 0,
    });

    manifest.maps[flutterId] = {
      id: flutterId,
      webId,
      name: mapDef.name,
      subtitle: mapDef.subtitle || "",
      width: mapDef.width,
      height: mapDef.height,
      spawn: mapDef.spawn,
      isSafeZone: Boolean(mapDef.pvpZoneType === "safe" || webId === "ta_gia_trai" || webId === "ben_thuong"),
      portals:
        flutterId === "hang_ngam_khai_khieu"
          ? [
              {
                id: "hang_to_son_trai",
                label: "Bước Lên Cổ Nguyệt Sơn Trại →",
                x: 820,
                y: 240,
                targetMap: "ta_gia_trai",
                spawnX: 640,
                spawnY: 460,
              },
            ]
          : (mapDef.portals ?? []).map((p) => {
              const targetMap = mapTargetZone(p.targetMap);
              return {
                id: p.id,
                label: p.label,
                x: p.x,
                y: p.y,
                targetMap,
                spawnX: targetMap === "ban_long_bi_canh" ? 640 : targetMap === "hang_thach_nhu" ? 160 : (p.spawnX ?? 640),
                spawnY: targetMap === "ban_long_bi_canh" ? 610 : targetMap === "hang_thach_nhu" ? 430 : (p.spawnY ?? 450),
              };
            }),
      npcs: (mapDef.npcs ?? []).map((n) => ({
        id: n.id,
        name: n.name,
        title: cleanMobileDialog(n.title || ""),
        x: n.x,
        y: n.y,
        dialog: cleanMobileDialog(n.dialog || ""),
        action: n.action || "talk",
      })),
      herbPlots: (mapDef.gatherNodes ?? [])
        .filter((g) => g.kind === "herb_plot")
        .map((g) => ({ plotIndex: g.plotIndex ?? 0, x: g.x, y: g.y, label: g.label })),
      wildGuSpots: (mapDef.gatherNodes ?? [])
        .filter((g) => g.kind === "wild_gu")
        .map((g) => ({ guId: g.guId, x: g.x, y: g.y, label: g.label })),
      monsterSpawns: (mapDef.monsterSpawns ?? []).map((s) => ({
        type: s.type,
        x: s.x,
        y: s.y,
      })),
      waterRegions: (mapDef.waterRegions ?? []).map((w) => ({
        x: w.x,
        y: w.y,
        rx: w.rx,
        ry: w.ry,
      })),
    };

    // Bake NPC idle sheets
    for (const npc of mapDef.npcs ?? []) {
      const app = npcAppearanceForId(npc.id, npc.name);
      const sheets = getCharacterSheets(app);
      await savePng("characters/npc_" + npc.id + "_idle.png", sheets.idle.image, {
        frames: sheets.idle.frames.length,
        frameWidth: 64,
        frameHeight: 64,
        fps: sheets.idle.pixelfx.fps,
        anchorX: 32,
        anchorY: 59,
      });
    }
  }

  // 2. Bake Main Player Sprite Sheets (64x64 Hắc Bào Trâm Ngọc) + Portrait (88x88)
  statusEl.textContent = "Baking main character sheets & portrait...";
  const defApp = createDefaultAppearance();
  const pSheets = getCharacterSheets(defApp);
  for (const stateName of ["idle", "run", "attack", "dash", "hurt", "death"]) {
    const sh = pSheets[stateName];
    await savePng("characters/player_" + stateName + ".png", sh.image, {
      frames: sh.frames.length,
      frameWidth: 64,
      frameHeight: 64,
      fps: sh.pixelfx.fps,
      anchorX: 32,
      anchorY: 59,
    });
  }
  const portraitCanvas = document.createElement("canvas");
  portraitCanvas.width = 88;
  portraitCanvas.height = 88;
  drawCharacterPortrait(portraitCanvas, defApp);
  await savePng("characters/player_portrait.png", portraitCanvas, {
    frames: 1,
    frameWidth: 88,
    frameHeight: 88,
    anchorX: 44,
    anchorY: 44,
  });

  // 3. Bake All Monsters & Bosses referenced across maps
  statusEl.textContent = "Baking monsters and bosses...";
  const monsterMappings = [
    ["mong_canh_ma_anh", "mong_canh_ma_anh", false],
    ["coc_thao_nhan", "coc_thao_nhan", false],
    ["lon_rung", "lon_rung", false],
    ["ong_mat_rung", "ong_mat_rung", false],
    ["lon_rung_vuong", "lon_rung_vuong", true],
    ["thien_tri_ngu_vuong", "thien_tri_ngu_vuong", true],
    ["thiet_giap_bo_cap", "thiet_giap_bo_cap", false],
    ["thiet_giap_hat_vuong", "thiet_giap_hat_vuong", true],
    ["hao_dien_lang", "hao_dien_lang", false],
    ["tam_nha_dien_lang", "tam_nha_dien_lang", true],
    ["thach_hau", "thach_hau", false],
    ["thach_hau_vuong", "thach_hau_vuong", true],
    ["huyet_y_quy", "mac_vo_tam", true],
    ["dung_nham_giap", "xich_viem_thu", false],
    ["van_co_ta_lo_boss", "co_su_hac_bao", true],
    ["mac_vo_tam", "mac_vo_tam", true],
    ["xich_viem_thu", "xich_viem_thu", false],
    ["xich_viem_vuong", "xich_viem_vuong", true],
    ["ban_long_thach_ve", "ban_long_thach_ve", false],
    ["van_thu_vuong", "van_thu_vuong", true],
  ];

  for (const [flutterType, webType, isBoss] of monsterMappings) {
    const states = isBoss ? ["idle", "move", "telegraph", "attack"] : ["idle", "move", "attack"];
    for (const st of states) {
      const frames = getMonsterSpriteFrames(webType, st);
      const packed = packFrames(frames, (item) => item.canvas);
      if (packed) {
        await savePng("monsters/" + flutterType + "_" + st + ".png", packed.strip, {
          frames: packed.count,
          frameWidth: packed.fw,
          frameHeight: packed.fh,
          fps: 6,
          anchorX: packed.anchorX,
          anchorY: packed.anchorY,
        });
      }
    }
  }

  // Bake Vạn Thủ Bàn Long Boss (192x192 coiling dragon, 4 frames)
  for (const st of ["idle", "move", "telegraph", "attack"]) {
    const strip = document.createElement("canvas");
    strip.width = 192 * 4;
    strip.height = 192;
    const bctx = strip.getContext("2d");
    bctx.imageSmoothingEnabled = false;
    for (let f = 0; f < 4; f++) {
      bctx.save();
      bctx.translate(f * 192, 0);
      drawBanLongBossPixelArt(bctx, { x: 96, y: 128, hurtFlash: 0, hp: 5000, maxHp: 5000 }, f * 0.25, st === "telegraph" ? 1 : 0);
      bctx.restore();
    }
    await savePng("monsters/van_thu_ban_long_" + st + ".png", strip, {
      frames: 4,
      frameWidth: 192,
      frameHeight: 192,
      fps: 5,
      anchorX: 96,
      anchorY: 128,
    });
  }

  // 4. Bake Herb Garden Plot Sprites (56x42)
  statusEl.textContent = "Baking herb garden plots...";
  for (const stage of ["empty", "seedling", "sapling", "ready"]) {
    const spr = getHerbPlotSprite(stage, false, "hat_linh_thao", 0);
    if (spr) {
      await savePng("garden/plot_" + stage + ".png", spr.canvas, {
        frames: 1,
        frameWidth: spr.canvas.width,
        frameHeight: spr.canvas.height,
        anchorX: spr.anchorX,
        anchorY: spr.anchorY,
      });
    }
  }

  // 5. Bake All 15 Gu Worm Icons (28x28)
  statusEl.textContent = "Baking Gu Worm pixel icons...";
  const guIds = [
    "nguyet_quang", "hac_thi", "bach_thi", "dong_bi", "thu_bi",
    "tieu_sinh_co", "thanh_phong_luan", "tuu_trung", "quang_vu", "ngoc_bi",
    "huyet_nha", "thanh_doc", "bach_cot_kiem", "hoa_diem", "loi_dinh",
    "dan_khieu_hoa_than", "xoan_oc_cot_thuong", "ngan_trung_nguyet"
  ];
  for (const guId of guIds) {
    const guObj = GU_CATALOG[guId] || { id: guId, path: "nguyet_dao", color: "#5ef2d6" };
    const iconCanvas = getGuPixelCanvas(guObj);
    await savePng("gu_icons/" + guId + ".png", iconCanvas, {
      frames: 1,
      frameWidth: iconCanvas.width,
      frameHeight: iconCanvas.height,
      anchorX: Math.floor(iconCanvas.width / 2),
      anchorY: Math.floor(iconCanvas.height / 2),
    });
  }

  // 6. Bake Crisp Skill & Boss Projectiles (4-frame strips)
  statusEl.textContent = "Baking projectiles & VFX...";
  const projConfigs = [
    ["crescent_moon", "#5ef2d6", "#ffffff", "#ffd257"],
    ["boar_cleave", "#c98a4b", "#ffe1a8", "#ffffff"],
    ["blood_fang", "#eb2646", "#ffd6de", "#ff8096"],
    ["poison_dart", "#6be055", "#d8ffbd", "#ffffff"],
    ["bone_spear", "#ede6d6", "#ffffff", "#a89d8a"],
    ["fire_burst", "#ff7833", "#ffe066", "#ffffff"],
    ["lightning_arc", "#8cd3ff", "#ffffff", "#5ef2d6"],
    ["wind_wheel", "#6ef5c0", "#ffffff", "#5ef2d6"],
    ["combo_moon_wind", "#66ffe6", "#a8ffea", "#ffffff"],
    ["combo_blood_moon", "#eb2646", "#ffd6de", "#5ef2d6"],
    ["combo_tri_gu", "#ffd86b", "#5ef2d6", "#c98a4b"],
    ["boss_tidal_wave", "#22b8cf", "#87ffeb", "#ffffff"],
    ["boss_claw_wave", "#e69b45", "#fff2a6", "#ffffff"],
    ["boss_scale_lance", "#24a8a2", "#87ffeb", "#ffe15c"],
  ];
  for (const [style, c1, c2, c3] of projConfigs) {
    const frames = getProjectileFrames(style, c1, c2, c3);
    const packed = packFrames(frames, (c) => c);
    if (packed) {
      await savePng("vfx/" + style + ".png", packed.strip, {
        frames: packed.count,
        frameWidth: packed.fw,
        frameHeight: packed.fh,
        fps: 12,
        anchorX: Math.floor(packed.fw / 2),
        anchorY: Math.floor(packed.fh / 2),
      });
    }
  }

  await fetch("/done", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ manifest }),
  });
  statusEl.textContent = "DONE";
} catch (err) {
  await fetch("/done", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ error: err?.stack || String(err) }),
  });
  statusEl.textContent = "ERROR: " + err;
}
</script>
</body>
</html>`;

async function main() {
  const chromePath = findBrowserExe();
  mkdirSync(OUT_DIR, { recursive: true });

  let resolveDone;
  let rejectDone;
  const donePromise = new Promise((res, rej) => {
    resolveDone = res;
    rejectDone = rej;
  });

  const server = createServer((req, res) => {
    const urlPath = (req.url || "/").split("?")[0];
    if (urlPath === "/bake.html") {
      res.writeHead(200, { "Content-Type": "text/html; charset=utf-8" });
      res.end(BAKE_HTML);
      return;
    }

    if (urlPath === "/save" && req.method === "POST") {
      const chunks = [];
      req.on("data", (c) => chunks.push(c));
      req.on("end", () => {
        try {
          const payload = JSON.parse(Buffer.concat(chunks).toString("utf8"));
          const targetPath = resolve(OUT_DIR, payload.path);
          if (!targetPath.startsWith(OUT_DIR)) throw new Error("Invalid output path");
          mkdirSync(resolve(targetPath, ".."), { recursive: true });
          writeFileSync(targetPath, Buffer.from(payload.base64, "base64"));
          res.writeHead(200, { "Content-Type": "application/json" });
          res.end('{"ok":true}');
        } catch (err) {
          res.writeHead(500);
          res.end(String(err));
        }
      });
      return;
    }

    if (urlPath === "/done" && req.method === "POST") {
      const chunks = [];
      req.on("data", (c) => chunks.push(c));
      req.on("end", () => {
        try {
          const payload = JSON.parse(Buffer.concat(chunks).toString("utf8"));
          res.writeHead(200, { "Content-Type": "application/json" });
          res.end('{"ok":true}');
          if (payload.error) rejectDone(new Error(payload.error));
          else resolveDone(payload.manifest);
        } catch (err) {
          rejectDone(err);
        }
      });
      return;
    }

    const filePath = resolve(ROOT, "." + urlPath);
    if (!filePath.startsWith(ROOT) || !existsSync(filePath) || !statSync(filePath).isFile()) {
      res.writeHead(404);
      res.end("Not found");
      return;
    }
    const ext = extname(filePath).toLowerCase();
    res.writeHead(200, { "Content-Type": MIME_TYPES[ext] || "application/octet-stream" });
    res.end(readFileSync(filePath));
  });

  await new Promise((res) => server.listen(0, "127.0.0.1", res));
  const port = server.address().port;
  console.log(`[baker] Ephemeral server listening on 127.0.0.1:${port}, launching headless browser...`);

  const browser = spawn(
    chromePath,
    [
      "--headless=new",
      "--disable-gpu",
      "--no-sandbox",
      "--disable-extensions",
      "--window-size=1600,1100",
      `http://127.0.0.1:${port}/bake.html`,
    ],
    { stdio: "ignore" }
  );

  try {
    const timeout = setTimeout(() => rejectDone(new Error("Bake timeout after 90s")), 90000);
    const manifest = await donePromise;
    clearTimeout(timeout);
    const manifestPath = join(OUT_DIR, "manifest.json");
    writeFileSync(manifestPath, JSON.stringify(manifest, null, 2));
    console.log(
      `[baker] Baked ${Object.keys(manifest.sheets).length} PNG sheets & ${Object.keys(manifest.maps).length} maps -> ${manifestPath}`
    );
  } finally {
    try {
      browser.kill("SIGKILL");
    } catch {
      // ignore
    }
    await new Promise((res) => server.close(res));
    console.log("[baker] Closed ephemeral server and browser.");
  }
}

main().catch((err) => {
  console.error("[baker] ERROR:", err);
  process.exit(1);
});
