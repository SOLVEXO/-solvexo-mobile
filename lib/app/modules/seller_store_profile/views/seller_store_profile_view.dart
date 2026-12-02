import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/app/components/custom_refresh_wrapper.dart';
import 'package:book_store_app/app/modules/seller/widgets/screen_states.dart';
import 'package:book_store_app/app/modules/seller_store_profile/controllers/seller_store_profile_controller.dart';
import 'package:book_store_app/app/modules/seller_store_profile/widgets/store_about_card.dart';
import 'package:book_store_app/app/modules/seller_store_profile/widgets/store_announcement_bar_card.dart';
import 'package:book_store_app/app/modules/seller_store_profile/widgets/store_banners_entry_card.dart';
import 'package:book_store_app/app/modules/seller_store_profile/widgets/store_contact_card.dart';
import 'package:book_store_app/app/modules/seller_store_profile/widgets/store_edit_cover_section.dart';
import 'package:book_store_app/app/modules/seller_store_profile/widgets/store_edit_form_card.dart';
import 'package:book_store_app/app/modules/seller_store_profile/widgets/store_edit_logo_section.dart';
import 'package:book_store_app/app/modules/seller_store_profile/widgets/store_edit_save_bar.dart';
import 'package:book_store_app/app/modules/seller_store_profile/widgets/store_meta_card.dart';
import 'package:book_store_app/app/modules/seller_store_profile/widgets/store_pinned_products_card.dart';
import 'package:book_store_app/app/modules/seller_store_profile/widgets/store_profile_hero.dart';
import 'package:book_store_app/app/modules/seller_store_profile/widgets/store_stats_strip.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SellerStoreProfileView extends StatelessWidget {
  SellerStoreProfileView({super.key});

  final SellerStoreProfileController c = Get.put(
    SellerStoreProfileController(),
  );

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final loading = c.isLoading.value;
      final failed = c.loadFailed.value && c.store.value == null;
      final editing = c.isEditing.value;
      return Scaffold(
        appBar: CustomAppBarTwo(
          title: 'Store Profile',
          actions: [
            if (!loading && !failed)
              _BarAction(
                key: Key(editing ? 'cancelEdit' : 'startEdit'),
                label: editing ? 'Cancel' : 'Edit',
                icon: editing ? null : Icons.edit_outlined,
                onTap: editing ? c.cancelEditing : c.startEditing,
              ),
          ],
        ),
        body: loading
            ? const ListSkeleton(rows: 4, rowHeight: 96)
            : failed
            ? ErrorRetry(
                message: 'Could not load your store profile.',
                onRetry: c.refreshData,
              )
            : editing
            ? _EditBody(c: c)
            : _ProfileBody(c: c),
        bottomNavigationBar: editing && !loading
            ? StoreEditSaveBar(c: c, bottomInset: 0)
            : null,
      );
    });
  }
}

class _BarAction extends StatelessWidget {
  const _BarAction({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
  });
  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          margin: const EdgeInsets.only(right: 12),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: cs.primary),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: cs.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  final SellerStoreProfileController c;
  const _ProfileBody({required this.c});

  @override
  Widget build(BuildContext context) {
    return CustomRefreshWrapper(
      onRefresh: () => c.refreshData(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
        children: [
          StoreProfileHero(c: c),
          const SizedBox(height: 12),
          StoreStatsStrip(c: c),
          const SizedBox(height: 12),
          StoreAboutCard(c: c),
          const SizedBox(height: 12),
          StoreContactCard(c: c),
          const SizedBox(height: 12),
          StoreMetaCard(c: c),
          const SizedBox(height: 12),
          StorePinnedProductsCard(c: c),
          const SizedBox(height: 12),
          const StoreBannersEntryCard(),
          const SizedBox(height: 12),
          StoreAnnouncementBarCard(c: c),
        ],
      ),
    );
  }
}

class _EditBody extends StatelessWidget {
  final SellerStoreProfileController c;
  const _EditBody({required this.c});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        StoreEditLogoSection(c: c),
        const SizedBox(height: 12),
        StoreEditCoverSection(c: c),
        const SizedBox(height: 12),
        StoreEditFormCard(c: c),
      ],
    );
  }
}
