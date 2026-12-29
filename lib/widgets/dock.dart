
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../screens/search_screen.dart';

class Dock extends StatefulWidget {
  const Dock({super.key});

  @override
  State<Dock> createState() => _DockState();
}

class _DockState extends State<Dock> {
  String _activeItem = 'explore';

  static const Color _mint = Color(0xFFB8F5D8);
  static const Color _mintGlow = Color(0xFF8AF4C4);
  static const Color _text = Color(0xFFE2EAE4);
  static const Color _darkGreen = Color(0xFF193B2D);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final scale = width >= 1200
        ? 1.45
        : width >= 700
        ? 1.15
        : 1.0;

    double s(double value) => value * scale;

    Widget navItem({
      required String label,
      required String itemKey,
      required IconData icon,
      required VoidCallback onTap,
    }) {
      final isActive = _activeItem == itemKey;

      return Expanded(
        child: Semantics(
          button: true,
          selected: isActive,
          label: label,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(s(30)),
              onTap: () {
                setState(() {
                  _activeItem = itemKey;
                });
                onTap();
              },
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: s(5),
                  horizontal: s(3),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      width: isActive ? s(40) : s(36),
                      height: isActive ? s(40) : s(36),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: isActive
                            ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFFD7FFEC),
                            Color(0xFF8DE9BE),
                            Color(0xFF53BE91),
                          ],
                        )
                            : LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white.withValues(alpha: 0.10),
                            Colors.white.withValues(alpha: 0.025),
                          ],
                        ),
                        border: Border.all(
                          color: isActive
                              ? _mint
                              : Colors.white.withValues(alpha: 0.13),
                          width: s(1.1),
                        ),
                        boxShadow: isActive
                            ? [
                          BoxShadow(
                            color: _mintGlow.withValues(alpha: 0.38),
                            blurRadius: s(20),
                            spreadRadius: s(1),
                          ),
                          BoxShadow(
                            color: _mint.withValues(alpha: 0.18),
                            blurRadius: s(8),
                            offset: Offset(0, s(2)),
                          ),
                        ]
                            : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.10),
                            blurRadius: s(8),
                            offset: Offset(0, s(3)),
                          ),
                        ],
                      ),
                      child: Icon(
                        icon,
                        size: s(isActive ? 22 : 20),
                        color: isActive ? _darkGreen : _text,
                      ),
                    ),
                    SizedBox(height: s(3)),
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutCubic,
                      style: TextStyle(
                        fontSize: s(isActive ? 9.5 : 9),
                        fontWeight:
                        isActive ? FontWeight.w800 : FontWeight.w600,
                        letterSpacing: s(0.35),
                        color: isActive ? _mint : _text,
                      ),
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(height: s(2)),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutCubic,
                      width: isActive ? s(24) : 0,
                      height: s(2.5),
                      decoration: BoxDecoration(
                        color: _mint,
                        borderRadius: BorderRadius.circular(s(10)),
                        boxShadow: isActive
                            ? [
                          BoxShadow(
                            color: _mintGlow.withValues(alpha: 0.45),
                            blurRadius: s(8),
                          ),
                        ]
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: s(8)),
        child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: s(300)),
          child: ClipRRect(
          borderRadius: BorderRadius.circular(s(32)),
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: s(18),
              sigmaY: s(18),
            ),
            child: Container(
              constraints: BoxConstraints(minHeight: s(76)),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(s(32)),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF245344).withValues(alpha: 0.88),
                    const Color(0xFF0B2A21).withValues(alpha: 0.96),
                    const Color(0xFF061B15).withValues(alpha: 0.94),
                  ],
                ),
                border: Border.all(
                  color: _mint.withValues(alpha: 0.60),
                  width: s(1.2),
                ),
                boxShadow: [
                  BoxShadow(
                    color: _mintGlow.withValues(alpha: 0.15),
                    blurRadius: s(20),
                    spreadRadius: s(1),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.28),
                    blurRadius: s(24),
                    offset: Offset(0, s(9)),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: s(30),
                    right: s(30),
                    child: Container(
                      height: s(1.2),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.white.withValues(alpha: 0.45),
                            Colors.white.withValues(alpha: 0.12),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: s(6),
                      vertical: s(5),
                    ),
                    child: Row(
                      children: [
                        navItem(
                          label: 'BACK',
                          itemKey: 'back',
                          icon: Icons.arrow_back_rounded,
                          onTap: () {
                            innerNav.currentState?.maybePop();
                          },
                        ),
                        navItem(
                          label: 'EXPLORE',
                          itemKey: 'explore',
                          icon: Icons.map_rounded,
                          onTap: goHome,
                        ),
                        navItem(
                          label: 'SEARCH',
                          itemKey: 'search',
                          icon: Icons.search_rounded,
                          onTap: () {
                            go(const SearchScreen(), 'search');
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        ),
        ),
      ),
    );
  }
}
