import 'package:book_store_app/app/data/repositories/library_repository.dart';
import 'package:book_store_app/app/modules/library/models/library_models.dart';
import 'package:book_store_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/shared_prefrences/app_prefrences.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// "Continue learning" card on Home: the buyer's first started, unfinished
/// course (GET /api/courses/mine). Hidden for guests, when nothing has been
/// started, or when the request fails — never a placeholder.
class ContinueLearningCard extends StatefulWidget {
  const ContinueLearningCard({super.key});

  @override
  State<ContinueLearningCard> createState() => _ContinueLearningCardState();
}

class _ContinueLearningCardState extends State<ContinueLearningCard> {
  LibraryCourse? _course;
  Worker? _userWorker;

  @override
  void initState() {
    super.initState();
    _load();
    if (Get.isRegistered<ProfileController>()) {
      _userWorker = ever(Get.find<ProfileController>().user, (_) => _load());
    }
  }

  @override
  void dispose() {
    _userWorker?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      if (!await AppPreferences.isBuyerSession()) {
        if (mounted && _course != null) setState(() => _course = null);
        return;
      }
      final courses = await LibraryRepository().fetchCourses();
      final c = courses.firstWhereOrNull((c) => c.started && (c.progress ?? 0) < 100 && !c.accessExpired && c.slug != null);
      if (mounted) setState(() => _course = c);
    } catch (_) {
      // A personal card never blocks Home.
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _course;
    if (c == null) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final pct = (c.progress ?? 0).clamp(0, 100).toDouble();
    return LuxeRise(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 0),
        child: Semantics(
          button: true,
          label: c.title,
          child: GestureDetector(
            onTap: () => Get.toNamed(Routes.coursePlayer, arguments: {'slug': c.slug}),
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: cs.outlineVariant.withValues(alpha: .6)),
                boxShadow: Luxe.shadowSoft(dark),
              ),
              child: Row(
                children: [
                  SizedBox(width: 64, height: 84, child: LuxeProductCover(title: c.title, imageUrl: c.image, style: 'book', radius: 12)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('CONTINUE LEARNING'.tr,
                            style: const TextStyle(fontSize: 11, letterSpacing: 1.4, fontWeight: FontWeight.w600, color: Luxe.goldDeep)),
                        const SizedBox(height: 3),
                        Text(c.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, height: 1.25, fontWeight: FontWeight.w600, color: cs.onSurface)),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(child: LuxeProgressBar(value: pct / 100)),
                            const SizedBox(width: 10),
                            Text('${pct.round()}%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurface)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
