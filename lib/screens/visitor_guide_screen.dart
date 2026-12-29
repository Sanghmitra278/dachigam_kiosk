import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

/// Visitor guide PDF screen for the Dachigam kiosk.
///
/// Expected bundled asset:
/// assets/content/media/documents/visitor_guide.pdf
///
/// If your file has a different name or location, update [pdfAsset].
class VisitorGuideScreen extends StatelessWidget {
  const VisitorGuideScreen({super.key});

  static const String pdfAsset =
      'assets/content/media/documents/visitor-guide.pdf';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101713),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101713),
        foregroundColor: Colors.white,
        title: const Text('Visitor Guide'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(top: 36,right: 16),
            child: Text(
              'DACHIGAM NATIONAL PARK',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: const Color(0xFFB9D4B7),
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: PdfViewer.asset(
          pdfAsset,
          params: const PdfViewerParams(
            backgroundColor: Color(0xFFE7E8E3),
          ),
        ),
      ),
    );
  }
}
