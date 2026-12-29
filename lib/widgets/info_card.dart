import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../ui.dart';

class InfoCard extends StatelessWidget {
  final String? image;
  final String title;
  final String sub;
  final String status;
  final String? heroTag;
  final VoidCallback onTap;

  const InfoCard({
    super.key,
    this.image,
    required this.title,
    this.sub = '',
    this.status = '',
    this.heroTag,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final imageWidget = MediaImage(image, aspect: 4 / 3);
    return Material(
      color: K.ink1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sz.f(12)),
        side: const BorderSide(color: K.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 6,
              child: SizedBox(
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (heroTag != null)
                      Hero(tag: heroTag!, child: imageWidget)
                    else
                      imageWidget,
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: Sz.f(52),
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.55),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (isIllustration(image))
                      Positioned(
                        left: Sz.f(8),
                        bottom: Sz.f(8),
                        child: const IllustrationTag(),
                      ),
                    Positioned(
                      right: Sz.f(8),
                      top: Sz.f(8),
                      child: Container(
                        padding: EdgeInsets.all(Sz.f(6)),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.42),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_outward_rounded,
                          size: Sz.f(15),
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 4,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  Sz.f(12),
                  Sz.f(10),
                  Sz.f(12),
                  Sz.f(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tDisplay(13),
                    ),
                    if (sub.isNotEmpty) ...[
                      SizedBox(height: Sz.f(4)),
                      Text(
                        sub,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tBody(
                          10,
                          color: K.muted,
                          style: FontStyle.italic,
                        ),
                      ),
                    ],
                    const Spacer(),
                    if (status.isNotEmpty)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Pill(status),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
