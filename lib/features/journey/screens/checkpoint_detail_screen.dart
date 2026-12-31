import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:summora/core/theme/app_theme.dart';
import 'package:summora/core/utils/formatters.dart';
import 'package:summora/core/widgets/app_widgets.dart';
import 'package:summora/data/models/models.dart';
import 'package:summora/data/repositories/app_controller.dart';
import 'package:summora/core/services/share_postcard_service.dart';
import 'package:summora/shared/widgets/primary_button.dart';

// ---------------- Checkpoint postcard modal ----------------

Future<void> showCheckpointModal(BuildContext context, AppController controller, PendingUnlock unlock) {
  final exp = unlock.expedition;
  final cp = unlock.checkpoint;
  final run = controller.runs.firstWhere((r) => r.id == unlock.runId);
  final next = exp.nextCheckpointAfter(cp.km);
  final unlockedDateRaw = controller.unlockDateOf(run.id, cp.id);
  final unlockedDate = unlockedDateRaw == null ? null : DateTime.tryParse(unlockedDateRaw);
  final boundaryKey = GlobalKey();

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (sheetCtx) {
      return SafeArea(
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            RepaintBoundary(
              key: boundaryKey,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Stack(children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                child: NetworkPhoto(url: cp.imageUrl, height: 250, width: double.infinity),
              ),
              Positioned(
                top: 16,
                right: 16,
                child: GestureDetector(
                  onTap: () => Navigator.pop(sheetCtx),
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.35), shape: BoxShape.circle),
                    child: const Icon(Icons.close, color: Colors.white, size: 18),
                  ),
                ),
              ),
              Positioned(
                left: 20,
                bottom: 18,
                child: Transform.rotate(
                  angle: -0.06,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white, width: 1.5)),
                    child: Text('CHECKPOINT REACHED • ${fmtKm(cp.km)} KM',
                        style: GoogleFonts.inter(fontSize: 11.5, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 0.6)),
                  ),
                ),
              ),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(cp.name, style: displayStyle(30)),
                const SizedBox(height: 4),
                Text(cp.tagline, style: bodyStyle(15, color: AppColors.accent, weight: FontWeight.w600)),
                const SizedBox(height: 14),
                Text(cp.story, style: bodyStyle(15, color: const Color(0xFF35423B), height: 1.55)),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                  decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
                  child: Row(children: [
                    _meta(Icons.landscape_outlined, '${fmtInt(cp.elevationM)} m'),
                    const SizedBox(width: 18),
                    _meta(Icons.straighten, '${fmtKm(cp.km)} km'),
                    if (unlockedDate != null) ...[
                      const SizedBox(width: 18),
                      _meta(Icons.calendar_today_outlined, fmtDate(unlockedDate)),
                    ],
                  ]),
                ),
                if (next != null) ...[
                  const SizedBox(height: 14),
                  Text('Next: ${next.name} — ${fmtKm(next.km - cp.km)} km further along your route.',
                      style: bodyStyle(13.5, color: AppColors.muted)),
                ],
              ]),
            ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Column(children: [
                const SizedBox(height: 22),
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final text = 'I reached ${cp.name} (${fmtKm(cp.km)} km) on my ${exp.name} expedition with SummitTrail!';
                        final shared = await SharePostcardService.shareBoundary(
                          boundaryKey,
                          text: text,
                          fileName: 'summitrail_${cp.id}.png',
                        );
                        if (!shared) {
                          await Clipboard.setData(ClipboardData(text: text));
                          if (sheetCtx.mounted) {
                            ScaffoldMessenger.of(sheetCtx).showSnackBar(const SnackBar(content: Text('Postcard text copied — ready to share')));
                          }
                        }
                      },
                      icon: const Icon(Icons.share_outlined, size: 18),
                      label: const Text('Share Postcard'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.pine,
                        side: const BorderSide(color: AppColors.pine),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                        textStyle: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: PrimaryButton(text: 'Continue', onPressed: () => Navigator.pop(sheetCtx))),
                ]),
                const SizedBox(height: 14),
              ]),
            ),
          ]),
        ),
      );
    },
  );
}

Widget _meta(IconData icon, String text) {
  return Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, size: 17, color: AppColors.pine),
    const SizedBox(width: 6),
    Text(text,
        style: GoogleFonts.inter(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.pineDark, fontFeatures: const [FontFeature.tabularFigures()])),
  ]);
}
