import 'package:flutter/material.dart';
import '../../config/game_config.dart';
import '../../data/repositories/account_repository.dart';
import '../../domain/models/player_profile.dart';
import '../../domain/models/realm_stage.dart';
import '../theme/dark_iron_theme.dart';

class GateScreen extends StatefulWidget {
  const GateScreen({
    super.key,
    required this.repository,
    required this.onEnterWorld,
  });

  final AccountRepository repository;
  final VoidCallback onEnterWorld;

  @override
  State<GateScreen> createState() => _GateScreenState();
}

class _GateScreenState extends State<GateScreen> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _daoHieuCtrl = TextEditingController();
  final _charNameCtrl = TextEditingController(text: 'Cổ Nguyệt Phương');

  bool _isRegister = false;
  int? _creatingSlotIndex;
  String _selectedVitalGu = 'nguyet_quang';
  String _selectedAptitude = 'Binh';

  static const _starterChoices = [
    ('nguyet_quang', 'Nguyệt Quang Cổ', 'Nguyệt Đạo', '#5ef2d6'),
    ('hac_thi', 'Hắc Thỉ Cổ', 'Lực Đạo', '#c98a4b'),
    ('dong_bi', 'Đồng Bì Cổ', 'Thổ Đạo', '#d49548'),
    ('tieu_sinh_co', 'Sinh Cơ Thảo', 'Mộc Đạo', '#5fbf8a'),
    ('thanh_phong_luan', 'Thanh Phong Luân', 'Phong Đạo', '#6ef5c0'),
  ];

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    _daoHieuCtrl.dispose();
    _charNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitAuth() async {
    final user = _userCtrl.text.trim();
    final pass = _passCtrl.text;
    if (_isRegister) {
      await widget.repository.register(
        username: user,
        password: pass,
        daoHieu: _daoHieuCtrl.text.trim().isEmpty ? user : _daoHieuCtrl.text.trim(),
      );
    } else {
      await widget.repository.login(user, pass);
    }
  }

  Future<void> _confirmCreateChar() async {
    final slotIdx = _creatingSlotIndex;
    if (slotIdx == null) return;
    final choice = _starterChoices.firstWhere(
      (e) => e.$1 == _selectedVitalGu,
      orElse: () => _starterChoices.first,
    );
    final rawName = _charNameCtrl.text.trim();
    final slot = CharacterSlot.createNew(
      slotIndex: slotIdx,
      name: rawName.isEmpty ? 'Cổ Sư ${slotIdx + 1}' : rawName,
      aptitudeId: _selectedAptitude,
      vitalGuId: choice.$1,
      pathName: choice.$3,
      pathColorHex: choice.$4,
    );
    await widget.repository.selectOrCreateCharacter(slotIdx, slot);
    setState(() => _creatingSlotIndex = null);
    widget.onEnterWorld();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GameConfig.bgDeep,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.repository,
          builder: (context, _) {
            final profile = widget.repository.profile;
            return Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.1,
                  colors: [Color(0xFF1A1417), Color(0xFF0A0D10)],
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: profile == null
                  ? _buildAuthView()
                  : (_creatingSlotIndex != null
                      ? _buildCreateCharView()
                      : _buildCharacterSelectView(profile)),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAuthView() {
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Image.asset(
                    'assets/baked/characters/player_portrait.png',
                    width: 52,
                    height: 52,
                    filterQuality: FilterQuality.none,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CỔ CHÂN NHÂN · CỔ TIÊN LỘ',
                          style: TextStyle(
                            color: GameConfig.bronzeGold,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Bản App Thuần iOS · Đồng Bộ Cloudflare Online',
                          style: TextStyle(
                            color: GameConfig.textMuted,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              DarkIronFrame(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          color: widget.repository.serverReachable
                              ? const Color(0xFF56E39F)
                              : const Color(0xFFE09F3E),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          widget.repository.serverReachable
                              ? 'Máy chủ Online Cloudflare: Đã sẵn sàng'
                              : 'Chế độ Offline dự phòng (hoặc đang kết nối lại)',
                          style: const TextStyle(
                            color: GameConfig.textBone,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '• Đăng nhập cùng tài khoản để đồng bộ nhân vật & đánh Boss, tỷ thí Lôi Đài PvP với người chơi khác.\n• Hỗ trợ chơi Offline Tán Tu ngay lập tức khi không có mạng.',
                      style: TextStyle(color: GameConfig.textMuted, fontSize: 11, height: 1.45),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          flex: 5,
          child: SingleChildScrollView(
            child: DarkIronFrame(
              borderColor: GameConfig.bronzeDim,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: DarkIronButton(
                          label: 'ĐĂNG NHẬP',
                          compact: true,
                          accent: !_isRegister ? GameConfig.bronzeGold : GameConfig.ironBorder,
                          fill: !_isRegister ? GameConfig.crimsonHp : GameConfig.ironDark,
                          onTap: () => setState(() => _isRegister = false),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DarkIronButton(
                          label: 'ĐĂNG KÝ MỚI',
                          compact: true,
                          accent: _isRegister ? GameConfig.bronzeGold : GameConfig.ironBorder,
                          fill: _isRegister ? GameConfig.crimsonHp : GameConfig.ironDark,
                          onTap: () => setState(() => _isRegister = true),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _ironInput(_userCtrl, 'Tên tài khoản (a-z, 0-9)'),
                  const SizedBox(height: 8),
                  _ironInput(_passCtrl, 'Mật khẩu (tối thiểu 6 ký tự)', obscure: true),
                  if (_isRegister) ...[
                    const SizedBox(height: 8),
                    _ironInput(_daoHieuCtrl, 'Đạo hiệu hiển thị (tuỳ chọn)'),
                  ],
                  if (widget.repository.error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      widget.repository.error!,
                      style: const TextStyle(color: Color(0xFFFF6B6B), fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DarkIronButton(
                          label: widget.repository.isBusy
                              ? 'Đang xử lý...'
                              : (_isRegister ? 'Tạo Tài Khoản & Vào' : 'Đăng Nhập Online'),
                          fill: GameConfig.crimsonHp,
                          onTap: widget.repository.isBusy ? null : _submitAuth,
                        ),
                      ),
                      const SizedBox(width: 8),
                      DarkIronButton(
                        label: 'Chơi Offline',
                        accent: GameConfig.jadeSpirit,
                        onTap: widget.repository.isBusy
                            ? null
                            : () => widget.repository.enterOfflineGuest(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCharacterSelectView(AccountProfile profile) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CHỌN HÓA THÂN · ${profile.daoHieu.toUpperCase()}',
                  style: const TextStyle(
                    color: GameConfig.bronzeGold,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  profile.isOfflineGuest
                      ? 'Chế độ Offline trên iPhone'
                      : 'Tài khoản Online: @${profile.username}',
                  style: const TextStyle(color: GameConfig.textMuted, fontSize: 11),
                ),
              ],
            ),
            DarkIronButton(
              label: 'Đăng Xuất',
              compact: true,
              accent: GameConfig.crimsonBright,
              onTap: () => widget.repository.logout(),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Row(
            children: List.generate(3, (idx) {
              final slot = profile.characters[idx];
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: idx < 2 ? 12 : 0),
                  child: DarkIronFrame(
                    borderColor:
                        slot != null ? GameConfig.bronzeGold : GameConfig.ironBorder,
                    child: slot == null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.person_add_alt_1, color: GameConfig.textMuted, size: 32),
                              const SizedBox(height: 8),
                              Text(
                                'Ô Nhân Vật ${idx + 1}',
                                style: const TextStyle(color: GameConfig.textBone, fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 10),
                              DarkIronButton(
                                label: 'Tạo Cổ Sư Mới',
                                fill: GameConfig.crimsonHp,
                                onTap: () => setState(() => _creatingSlotIndex = idx),
                              ),
                            ],
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    slot.name,
                                    style: const TextStyle(
                                      color: GameConfig.bronzeGold,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${getRealmStageInfo(slot.realmLevel).title}\nLưu phái: ${slot.pathName}\nNguyên thạch: ${slot.primevalStones}',
                                    style: const TextStyle(
                                      color: GameConfig.textBone,
                                      fontSize: 11.5,
                                      height: 1.45,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: DarkIronButton(
                                      label: 'Vào Sơn Trại',
                                      fill: GameConfig.crimsonHp,
                                      onTap: () async {
                                        await widget.repository.selectSlot(idx);
                                        widget.onEnterWorld();
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  DarkIronButton(
                                    label: 'Xóa',
                                    compact: true,
                                    accent: GameConfig.crimsonBright,
                                    onTap: () => widget.repository.deleteCharacterSlot(idx),
                                  ),
                                ],
                              ),
                            ],
                          ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildCreateCharView() {
    return DarkIronFrame(
      borderColor: GameConfig.bronzeGold,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'KHỞI TẠO CỔ SƯ · CHỌN CỔ BẢN MỆNH & TƯ CHẤT',
                style: TextStyle(color: GameConfig.bronzeGold, fontSize: 14, fontWeight: FontWeight.w900),
              ),
              DarkIronButton(
                label: 'Quay Lại',
                compact: true,
                onTap: () => setState(() => _creatingSlotIndex = null),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ironInput(_charNameCtrl, 'Danh xưng Cổ Sư'),
                      const SizedBox(height: 10),
                      const Text(
                        'Chọn Tư Chất Không Khiếu:',
                        style: TextStyle(color: GameConfig.textMuted, fontSize: 11.5, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: ListView(
                          children: aptitudesCatalog.values.map((apt) {
                            final selected = _selectedAptitude == apt.id;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: DarkIronButton(
                                label: apt.name,
                                compact: true,
                                fill: selected ? GameConfig.crimsonHp : GameConfig.ironMid,
                                accent: selected ? GameConfig.bronzeGold : GameConfig.ironBorder,
                                onTap: () => setState(() => _selectedAptitude = apt.id),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Chọn Cổ Trùng Bản Mệnh Khởi Đầu:',
                        style: TextStyle(color: GameConfig.textMuted, fontSize: 11.5, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: GridView.count(
                          crossAxisCount: 2,
                          childAspectRatio: 3.1,
                          mainAxisSpacing: 6,
                          crossAxisSpacing: 6,
                          children: _starterChoices.map((c) {
                            final sel = _selectedVitalGu == c.$1;
                            return DarkIronButton(
                              label: '${c.$2} (${c.$3})',
                              compact: true,
                              fill: sel ? GameConfig.crimsonHp : GameConfig.ironMid,
                              accent: sel ? GameConfig.bronzeGold : GameConfig.ironBorder,
                              onTap: () => setState(() => _selectedVitalGu = c.$1),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: DarkIronButton(
                          label: 'XÁC NHẬN NHẬP THẾ',
                          fill: GameConfig.crimsonHp,
                          onTap: _confirmCreateChar,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ironInput(TextEditingController ctrl, String hint, {bool obscure = false}) {
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      style: const TextStyle(color: GameConfig.textBone, fontSize: 12.5),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: GameConfig.textMuted, fontSize: 12),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        filled: true,
        fillColor: const Color(0xFF0E1216),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: GameConfig.ironBorder, width: 1.5),
          borderRadius: BorderRadius.zero,
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: GameConfig.bronzeGold, width: 1.5),
          borderRadius: BorderRadius.zero,
        ),
      ),
    );
  }
}
