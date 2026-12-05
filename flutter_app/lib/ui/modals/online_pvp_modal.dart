import 'package:flutter/material.dart';
import '../../config/game_config.dart';
import '../../domain/models/online_models.dart';
import '../../game/co_tien_lo_game.dart';
import '../theme/dark_iron_theme.dart';

class OnlinePvpModal extends StatefulWidget {
  const OnlinePvpModal({
    super.key,
    required this.game,
    required this.onClose,
  });

  final CoTienLoGame game;
  final VoidCallback onClose;

  @override
  State<OnlinePvpModal> createState() => _OnlinePvpModalState();
}

class _OnlinePvpModalState extends State<OnlinePvpModal> {
  final _chatCtrl = TextEditingController();
  int _tabIndex = 0;
  List<LeaderboardEntry> _leaderboard = [];
  bool _loadingLb = false;

  @override
  void initState() {
    super.initState();
    _loadLeaderboard();
  }

  Future<void> _loadLeaderboard() async {
    setState(() => _loadingLb = true);
    final rows = await widget.game.repository.getLeaderboard();
    if (mounted) {
      setState(() {
        _leaderboard = rows;
        _loadingLb = false;
      });
    }
  }

  @override
  void dispose() {
    _chatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hud = widget.game.hud;
    return Center(
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.84,
        height: MediaQuery.of(context).size.height * 0.84,
        child: DarkIronFrame(
          borderColor: GameConfig.bronzeGold,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      DarkIronButton(
                        label: 'Cổ Sư & PvP (${hud.remotePlayers.length})',
                        compact: true,
                        fill: _tabIndex == 0 ? GameConfig.crimsonHp : GameConfig.ironMid,
                        onTap: () => setState(() => _tabIndex = 0),
                      ),
                      const SizedBox(width: 6),
                      DarkIronButton(
                        label: 'Truyền Âm Thế Giới',
                        compact: true,
                        fill: _tabIndex == 1 ? GameConfig.crimsonHp : GameConfig.ironMid,
                        onTap: () => setState(() => _tabIndex = 1),
                      ),
                      const SizedBox(width: 6),
                      DarkIronButton(
                        label: 'Thiên Kiêu Bảng',
                        compact: true,
                        fill: _tabIndex == 2 ? GameConfig.crimsonHp : GameConfig.ironMid,
                        onTap: () {
                          setState(() => _tabIndex = 2);
                          _loadLeaderboard();
                        },
                      ),
                    ],
                  ),
                  DarkIronButton(label: 'Đóng', compact: true, onTap: widget.onClose),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _tabIndex == 0
                    ? _buildPlayersTab(hud)
                    : (_tabIndex == 1 ? _buildChatTab(hud) : _buildLeaderboardTab()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayersTab(HudViewModel hud) {
    if (hud.remotePlayers.isEmpty) {
      return const Center(
        child: Text(
          'Chưa có Cổ Sư nào khác ở bản đồ này.\nRủ bạn bè cài cùng app iOS để thấy nhau trực tiếp & tỷ thí Lôi Đài!',
          textAlign: TextAlign.center,
          style: TextStyle(color: GameConfig.textMuted, fontSize: 12),
        ),
      );
    }
    return ListView(
      children: hud.remotePlayers.map((rp) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: DarkIronFrame(
            padding: const EdgeInsets.all(8),
            backgroundColor: GameConfig.ironMid,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${rp.name} (Cảnh giới ${rp.realmLevel})',
                      style: const TextStyle(
                        color: GameConfig.bronzeGold,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Lưu phái: ${rp.pathName} · HP ${rp.hp.round()}/${rp.maxHp.round()}',
                      style: const TextStyle(color: GameConfig.textMuted, fontSize: 10.5),
                    ),
                  ],
                ),
                DarkIronButton(
                  label: 'Thách Đấu PvP',
                  compact: true,
                  fill: GameConfig.crimsonHp,
                  onTap: () {
                    widget.game.socketService.sendPvpChallenge(rp.charKey);
                    widget.onClose();
                  },
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildChatTab(HudViewModel hud) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            children: hud.recentChat.map((m) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '[${m.pathName}] ${m.senderName}: ${m.message}',
                  style: const TextStyle(color: GameConfig.textBone, fontSize: 11.5),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _chatCtrl,
                style: const TextStyle(color: GameConfig.textBone, fontSize: 12),
                decoration: const InputDecoration(
                  hintText: 'Nhập lời truyền âm gửi toàn khu...',
                  hintStyle: TextStyle(color: GameConfig.textMuted, fontSize: 11.5),
                  isDense: true,
                  filled: true,
                  fillColor: Color(0xFF0E1216),
                  contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: GameConfig.ironBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: GameConfig.bronzeGold),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            DarkIronButton(
              label: 'Gửi',
              fill: GameConfig.crimsonHp,
              onTap: () {
                final text = _chatCtrl.text.trim();
                if (text.isEmpty) return;
                _chatCtrl.clear();
                widget.game.socketService.sendChat(text);
                widget.game.repository.sendWorldChat(text);
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLeaderboardTab() {
    if (_loadingLb) {
      return const Center(child: CircularProgressIndicator(color: GameConfig.bronzeGold));
    }
    if (_leaderboard.isEmpty) {
      return const Center(
        child: Text(
          'Bảng Thiên Kiêu chưa có dữ liệu hoặc chưa có tài khoản đăng ký Online.',
          style: TextStyle(color: GameConfig.textMuted, fontSize: 12),
        ),
      );
    }
    return ListView.builder(
      itemCount: _leaderboard.length,
      itemBuilder: (context, i) {
        final row = _leaderboard[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: DarkIronFrame(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            backgroundColor: GameConfig.ironMid,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '#${i + 1} ${row.name} (${row.pathName})',
                  style: TextStyle(
                    color: i == 0 ? GameConfig.bronzeGold : GameConfig.textBone,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Cấp ${row.realmLevel} · Boss ${row.bossesSlain} · PvP ${row.honorPoints}',
                  style: const TextStyle(color: GameConfig.textMuted, fontSize: 11),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
