// ---------------------------------------------------------------- Emergency
import 'package:material_ui/material_ui.dart';

import '../store.dart';
import '../theme.dart';
import '../ui.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageList(
      children: [
        const SectionHead(
          'Help',
          'Emergency contacts',
          intro: 'In an emergency, call one of these numbers or tell the nearest park staff member.',
        ),
        for (final c in store.list('contacts'))
          Builder(
            builder: (_) {
              final n = str(c['number']);
              final numeric = RegExp(r'^[0-9 +\-]+$').hasMatch(n);
              final national = ['112', '108', '101', '100'].contains(n);
              return Panel(
                border: national ? K.alert : K.line,
                child: Row(
                  children: [
                    SizedBox(
                      width: Sz.f(78),
                      child: Text(
                        n,
                        style: numeric
                            ? tDisplay(24, color: K.alert)
                            : tBody(
                                9.5,
                                color: K.gold,
                                weight: FontWeight.w700,
                              ),
                      ),
                    ),
                    SizedBox(width: Sz.f(8)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            str(c['name']),
                            style: tBody(12.5, weight: FontWeight.w700),
                          ),
                          if (str(c['note']).isNotEmpty)
                            Text(
                              str(c['note']),
                              style: tBody(9.5, color: K.muted),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        const Notice(
          'Never approach a wild animal. If you see an injured animal or a lost visitor, inform park staff immediately.',
        ),
      ],
    );
  }
}
