// ---------------------------------------------------------------- Feedback
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../store.dart';
import '../theme.dart';
import '../ui.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  int rating = 0;
  final likes = <String>{};
  String origin = '';
  final comment = TextEditingController();
  String err = '';
  bool done = false;
  Timer? _back;

  static const likeOptions = [
    'Wildlife sightings',
    'Information kiosk',
    'Cleanliness',
    'Guides and staff',
    'Facilities',
    'Scenery',
  ];
  static const originOptions = [
    'Jammu and Kashmir',
    'Other Indian state',
    'Outside India',
  ];

  @override
  void dispose() {
    comment.dispose();
    _back?.cancel();
    super.dispose();
  }

  Future<void> submit() async {
    if (rating == 0) {
      setState(() => err = 'Please choose a rating from 1 to 5 stars.');
      return;
    }
    final text = comment.text.trim();
    await store.addFeedback({
      't': DateTime.now().millisecondsSinceEpoch,
      'rating': rating,
      'likes': likes.toList(),
      'origin': origin,
      'comment': text.length > 600 ? text.substring(0, 600) : text,
    });
    store.track('feedback', 'feedback', '$rating');
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => done = true);
    _back = Timer(const Duration(seconds: 8), () {
      if (mounted) goHome();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (done) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.eco_outlined, size: Sz.f(48), color: K.chinar2),
            SizedBox(height: Sz.f(10)),
            Text('Thank you!', style: tDisplay(26)),
            SizedBox(height: Sz.f(6)),
            Text(
              'Your feedback helps us look after Dachigam.',
              style: tBody(12, color: K.muted),
            ),
            SizedBox(height: Sz.f(14)),
            Btn('Back to Home', primary: true, onTap: goHome),
          ],
        ),
      );
    }
    return PageList(
      children: [
        const SectionHead(
          'Feedback',
          'How was your visit?',
          intro: 'Your answers are anonymous.',
        ),
        Text('Your rating', style: tBody(11, weight: FontWeight.w700)),
        Row(
          children: [
            for (var n = 1; n <= 5; n++)
              Padding(
                padding: EdgeInsets.only(right: Sz.f(6)),
                child: Material(
                  color: K.ink1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Sz.f(8)),
                    side: const BorderSide(color: K.line),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(Sz.f(8)),
                    onTap: () => setState(() {
                      rating = n;
                      err = '';
                    }),
                    child: Padding(
                      padding: EdgeInsets.all(Sz.f(8)),
                      child: Icon(
                        n <= rating
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: Sz.f(28),
                        color: n <= rating ? K.gold : K.muted,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        Text('What did you like?', style: tBody(11, weight: FontWeight.w700)),
        ChipRow([
          for (final l in likeOptions)
            ChipBtn(
              l,
              on: likes.contains(l),
              onTap: () => setState(
                () => likes.contains(l) ? likes.remove(l) : likes.add(l),
              ),
            ),
        ]),
        Text('Where are you from?', style: tBody(11, weight: FontWeight.w700)),
        ChipRow([
          for (final o in originOptions)
            ChipBtn(
              o,
              on: origin == o,
              onTap: () => setState(() => origin = origin == o ? '' : o),
            ),
        ]),
        Text(
          'Comments or suggestions (optional)',
          style: tBody(11, weight: FontWeight.w700),
        ),
        TextField(
          controller: comment,
          maxLines: 4,
          maxLength: 600,
          style: tBody(11),
        ),
        if (err.isNotEmpty)
          Text(
            err,
            style: tBody(11, color: K.alert, weight: FontWeight.w700),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: Btn('Submit feedback', primary: true, onTap: submit),
        ),
      ],
    );
  }
}
