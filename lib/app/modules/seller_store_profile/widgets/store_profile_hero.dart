import 'package:book_store_app/app/components/common_image_view.dart';
import 'package:book_store_app/app/data/models/common_models/store_status_style.dart';
import 'package:book_store_app/app/modules/seller_store_profile/controllers/seller_store_profile_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StoreProfileHero extends StatelessWidget {
  final SellerStoreProfileController c;
  const StoreProfileHero({super.key, required this.c});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final s = c.store.value;
      final coverUrl = s?.coverImage ?? '';
      final logoUrl = s?.logo ?? '';
      final status = storeStatusStyle(s?.status ?? '');
      final category = c.categoryName;
      return ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(gradient: Luxe.heroGradient),
          child: Stack(
            children: [
              if (coverUrl.isNotEmpty) ...[
                Positioned.fill(
                  child: CommonImageView(url: coverUrl, fit: BoxFit.cover),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: .2),
                          Colors.black.withValues(alpha: .65),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
                  child: Column(
                    children: [
                      Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          gradient: Luxe.goldGradient,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        alignment: Alignment.center,
                        child: logoUrl.isEmpty
                            ? Text(
                                c.initials,
                                style: const TextStyle(
                                  fontFamily: Luxe.serif,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  color: Luxe.onGold,
                                ),
                              )
                            : ClipOval(
                                child: CommonImageView(
                                  url: logoUrl,
                                  fit: BoxFit.cover,
                                  width: 84,
                                  height: 84,
                                ),
                              ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        s?.name ?? '',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: Luxe.serif,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          if (category != '—')
                            LuxeBadge(
                              category,
                              tone: LuxeTone.gold,
                              icon: Icons.category_outlined,
                              dark: true,
                            ),
                          if (s != null)
                            LuxeBadge(
                              status.label,
                              tone:
                                  status.label.toLowerCase().startsWith(
                                    'active',
                                  )
                                  ? LuxeTone.ok
                                  : LuxeTone.warn,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
