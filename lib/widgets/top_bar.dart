import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../store.dart';
import '../ui.dart';

// Keep your existing project imports for store, theme, ui, and Antler.
// import '../store.dart';
// import '../theme.dart';
// import '../ui.dart';

class TopBar extends StatefulWidget {
  final VoidCallback onAdmin;
  final bool transparent;

  const TopBar({super.key, required this.onAdmin, this.transparent = false});

  @override
  State<TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<TopBar> {
  Timer? _clock;
  Timer? _hold;
  bool _holding = false;

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const _background = Color(0xFF0B1D15);
  static const _panel = Color(0xFF10271C);
  static const _border = Color(0xFF294638);
  static const _cream = Color(0xFFF3F2E8);
  static const _muted = Color(0xFF9EB2A3);
  static const _mint = Color(0xFFB9D4B7);
  static const _orange = Color(0xFFE99A4A);

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    _hold?.cancel();
    super.dispose();
  }

  void _down() {
    _hold?.cancel();
    setState(() => _holding = true);
    _hold = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() => _holding = false);
      widget.onAdmin();
    });
  }

  void _up() {
    _hold?.cancel();
    if (mounted && _holding) setState(() => _holding = false);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 360;
    final kiosk = width >= 900;
    final scale = kiosk ? (width / 1400).clamp(1.0, 1.35) : 1.0;

    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final time =
        '$hour:${now.minute.toString().padLeft(2, '0')} ${now.hour < 12 ? 'am' : 'pm'}';
    final date =
        '${_days[now.weekday - 1]}, ${now.day} ${_months[now.month - 1]}';

    final metaTitle = str(store.meta['title']).trim();
    final title = metaTitle.isEmpty ? 'Dachigam National Park' : metaTitle;

    return Container(
      width: double.infinity,
      decoration: widget.transparent
          ? const BoxDecoration(color: Colors.transparent)
          : const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF10281D),
                  Color(0xFF0B1D15),
                  Color(0xFF081810),
                ],
              ),
              border: Border(
                bottom: BorderSide(color: Color(0xFF31513D), width: 1.1),
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0x22000000),
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
            ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            (compact ? 11 : 16) * scale,
            (kiosk ? 16 : 9) * scale,
            (compact ? 11 : 16) * scale,
            (kiosk ? 16 : 9) * scale,
          ),
          child: Row(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (_) => _down(),
                onTapUp: (_) => _up(),
                onTapCancel: _up,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width:
                      (kiosk
                          ? 56
                          : compact
                          ? 40
                          : 44) *
                      scale,
                  height:
                      (kiosk
                          ? 56
                          : compact
                          ? 40
                          : 44) *
                      scale,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF245039),
                        Color(0xFF173925),
                        Color(0xFF10271C),
                      ],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _holding ? _orange : const Color(0xFF4A7657),
                      width: _holding ? 2 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.16),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Antler(
                    size: (kiosk ? 29 : 23) * scale,
                    color: _orange,
                  ),
                ),
              ),
              SizedBox(width: (compact ? 9 : 12) * scale),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _cream,
                        fontSize:
                            (kiosk
                                ? 18
                                : compact
                                ? 11.5
                                : 14) *
                            scale,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.1,
                        height: 1.15,
                      ),
                    ),
                    SizedBox(height: 4 * scale),
                    Row(
                      children: [
                        Container(
                          width: 5 * scale,
                          height: 5 * scale,
                          decoration: const BoxDecoration(
                            color: _mint,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 5 * scale),
                        Expanded(
                          child: Text(
                            compact
                                ? 'WILDLIFE • HERITAGE'
                                : 'VISITOR EXPERIENCE  •  WILDLIFE & HERITAGE',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _muted,
                              fontSize:
                                  (kiosk
                                      ? 10
                                      : compact
                                      ? 6.5
                                      : 7.6) *
                                  scale,
                              fontWeight: FontWeight.w700,
                              letterSpacing: compact ? 0.2 : 0.35,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: (compact ? 7 : 10) * scale),
              Container(
                constraints: BoxConstraints(
                  minWidth: (compact ? 61 : 74) * scale,
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: (compact ? 8 : 11) * scale,
                  vertical: (kiosk ? 10 : 7) * scale,
                ),
                decoration: BoxDecoration(
                  color: widget.transparent ? const Color(0x9910271C) : _panel,
                  borderRadius: BorderRadius.circular(12 * scale),
                  border: Border.all(color: const Color(0xFF365844), width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      time,
                      maxLines: 1,
                      style: TextStyle(
                        color: _cream,
                        fontSize:
                            (kiosk
                                ? 14
                                : compact
                                ? 8.5
                                : 10.5) *
                            scale,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
                    ),
                    SizedBox(height: 3 * scale),
                    Text(
                      date,
                      maxLines: 1,
                      style: TextStyle(
                        color: _muted,
                        fontSize:
                            (kiosk
                                ? 10
                                : compact
                                ? 6
                                : 7.2) *
                            scale,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
