import 'package:book_store_app/app/components/buyer_states.dart';
import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/utils/money.dart';
import 'package:book_store_app/app/data/repositories/notifications_repository.dart';
import 'package:book_store_app/app/data/repositories/retention_repository.dart';
import 'package:book_store_app/app/modules/category/models/product_model.dart';
import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:book_store_app/utils/toast_util.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

/// Wishlist share link + alerts (B6). Opened from the Wishlist app bar.
/// Alerts = the `promotions` notification preference: wishlist price-drop /
/// back-in-stock alerts are sent in that category (notification.types.ts).
class WishlistShareSheet extends StatefulWidget {
  const WishlistShareSheet({super.key, this.repo, this.prefs});
  final RetentionRepository? repo;
  final NotificationsRepository? prefs;

  static Future<void> open() => Get.bottomSheet(const WishlistShareSheet(), isScrollControlled: true, backgroundColor: Get.theme.colorScheme.surface);

  @override
  State<WishlistShareSheet> createState() => _WishlistShareSheetState();
}

class _WishlistShareSheetState extends State<WishlistShareSheet> {
  late final RetentionRepository _repo = widget.repo ?? RetentionRepository();
  late final NotificationsRepository _prefs = widget.prefs ?? NotificationsRepository();
  WishlistShare? _share;
  bool? _alerts;
  bool _loading = true, _failed = false, _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final share = await _repo.myShare();
      final p = await _prefs.getPreferences();
      final prefs = p?['prefs'] is Map ? p!['prefs'] as Map : const {};
      setState(() {
        _share = share;
        _alerts = prefs['promotions'] as bool? ?? true;
      });
    } catch (_) {
      setState(() => _failed = true);
    }
    setState(() => _loading = false);
  }

  Future<void> _run(Future<WishlistShare> Function() call) async {
    setState(() => _busy = true);
    try {
      final s = await call();
      setState(() => _share = s);
    } catch (_) {
      ToastUtil.showToast('Something went wrong. Please try again.'.tr);
    }
    setState(() => _busy = false);
  }

  Future<void> _toggleAlerts(bool v) async {
    final before = _alerts;
    setState(() => _alerts = v);
    if (!await _prefs.updatePreferences({'promotions': v})) setState(() => _alerts = before);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final s = _share;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: _loading
            ? const SizedBox(height: 160, child: Center(child: CircularProgressIndicator(strokeWidth: 2)))
            : _failed
                ? SizedBox(height: 240, child: BuyerError(message: 'Could not load your share link.'.tr, onRetry: _load))
                : SingleChildScrollView(
                    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: cs.outlineVariant, borderRadius: BorderRadius.circular(2)))),
                      const SizedBox(height: 16),
                      Text('Share your wishlist'.tr, style: TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: cs.onSurface)),
                      const SizedBox(height: 6),
                      Text('Anyone with the link can see the items in your wishlist.'.tr, style: TextStyle(fontSize: 12, height: 1.4, color: cs.onSurfaceVariant)),
                      const SizedBox(height: 14),
                      if (s?.active == true && s?.url != null) ...[
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: cs.surfaceContainerHighest.withValues(alpha: .5), borderRadius: BorderRadius.circular(16)),
                          child: SelectableText(s!.url!, key: const Key('shareUrl'), textDirection: TextDirection.ltr, style: TextStyle(fontSize: 14, color: cs.onSurface)),
                        ),
                        const SizedBox(height: 12),
                        Row(children: [
                          Expanded(
                            child: LuxeButton(
                              label: 'Copy'.tr,
                              icon: Icons.copy_rounded,
                              style: LuxeButtonStyle.ghost,
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: s.url!));
                                ToastUtil.showToast('Link copied'.tr);
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: LuxeButton(
                              key: const Key('shareWishlist'),
                              label: 'Share'.tr,
                              icon: Icons.share_rounded,
                              onPressed: () => SharePlus.instance.share(ShareParams(text: s.url!)),
                            ),
                          ),
                        ]),
                        TextButton(
                          key: const Key('stopSharing'),
                          style: TextButton.styleFrom(minimumSize: const Size(48, 48), foregroundColor: cs.error),
                          onPressed: _busy ? null : () => _run(_repo.revokeShare),
                          child: Text('Turn off the link'.tr),
                        ),
                      ] else
                        LuxeButton(
                          key: const Key('createShare'),
                          label: 'Create a share link'.tr,
                          icon: Icons.link_rounded,
                          onPressed: _busy ? null : () => _run(_repo.createShare),
                        ),
                      Divider(height: 28, color: cs.outlineVariant),
                      SwitchListTile(
                        key: const Key('wishlistAlerts'),
                        contentPadding: EdgeInsets.zero,
                        value: _alerts ?? true,
                        onChanged: _toggleAlerts,
                        activeColor: Luxe.onGold,
                        activeTrackColor: Luxe.gold,
                        title: Text('Price drop and back-in-stock alerts'.tr, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: cs.onSurface)),
                        subtitle: Text('Part of your offers notifications.'.tr, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                      ),
                    ]),
                  ),
      ),
    );
  }
}

/// Public shared wishlist (/wishlist/shared, args {token}; deep link
/// /wishlist/shared/:token). No sign-in needed.
class SharedWishlistView extends StatefulWidget {
  const SharedWishlistView({super.key, this.repo, this.token});
  final RetentionRepository? repo;
  final String? token;

  @override
  State<SharedWishlistView> createState() => _SharedWishlistViewState();
}

class _SharedWishlistViewState extends State<SharedWishlistView> {
  late final RetentionRepository _repo = widget.repo ?? RetentionRepository();
  late final String _token = widget.token ?? (Get.arguments is Map ? '${(Get.arguments as Map)['token'] ?? ''}' : '');
  List<Map>? _items;
  bool _failed = false, _gone = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _items = null;
      _failed = _gone = false;
    });
    try {
      final items = await _repo.sharedWishlist(_token);
      setState(() => _items = items);
    } catch (e) {
      final gone = (e is DioException && e.response?.statusCode == 404) || '$e'.contains('404');
      setState(() => gone ? _gone = true : _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (_gone) {
      body = BuyerEmpty(icon: Icons.link_off_rounded, title: 'This link is not available'.tr);
    } else if (_failed) {
      body = BuyerError(message: 'Could not load this wishlist.'.tr, onRetry: _load);
    } else if (_items == null) {
      body = const BuyerSkeleton();
    } else if (_items!.isEmpty) {
      body = BuyerEmpty(icon: Icons.favorite_border_rounded, title: 'This wishlist is empty'.tr);
    } else {
      body = GridView.builder(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 28),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: 0.6),
        itemCount: _items!.length,
        itemBuilder: (_, i) {
          final p = ProductModel.fromJson(Map<String, dynamic>.from(_items![i]));
          return LuxeRise(
            order: i > 5 ? 5 : i,
            child: LuxeProductCard(
              title: p.name,
              subtitle: p.sellerName,
              imageUrl: p.images.isEmpty ? null : p.images.first,
              coverStyle: p.coverStyle,
              priceText: p.price == 0 ? 'Free'.tr : Money.format(p.price, p.currency),
              rating: p.averageRating,
              ratingCount: p.totalRatings,
              onTap: () => Get.toNamed(Routes.productDetailsView, arguments: {'productId': p.id}),
            ),
          );
        },
      );
    }
    return Scaffold(appBar: CustomAppBarTwo(title: 'Shared wishlist'.tr), body: body);
  }
}

/// Referrals (/account/referrals): your code and link, the reward, stats,
/// and "Have a code?" for new buyers. All values from GET /api/referrals/me.
class ReferralsView extends StatefulWidget {
  const ReferralsView({super.key, this.repo});
  final RetentionRepository? repo;

  @override
  State<ReferralsView> createState() => _ReferralsViewState();
}

class _ReferralsViewState extends State<ReferralsView> {
  late final RetentionRepository _repo = widget.repo ?? RetentionRepository();
  final _code = TextEditingController();
  ReferralInfo? _info;
  bool _failed = false, _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _info = null;
      _failed = false;
    });
    try {
      final i = await _repo.myReferral();
      setState(() => _info = i);
    } catch (_) {
      setState(() => _failed = true);
    }
  }

  Future<void> _apply() async {
    if (_code.text.trim().isEmpty) return setState(() => _error = 'Enter a code.'.tr);
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await _repo.applyReferral(_code.text);
    setState(() {
      _busy = false;
      _error = err;
    });
    if (err == null) {
      ToastUtil.showToast('Referral code added'.tr);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final i = _info;
    Widget body;
    if (_failed) {
      body = BuyerError(message: 'Could not load referrals.'.tr, onRetry: _load);
    } else if (i == null) {
      body = const BuyerSkeleton(rows: 3);
    } else if (!i.enabled) {
      // Switched off on the server: the empty state only, nothing invented.
      body = BuyerEmpty(icon: Icons.card_giftcard_outlined, title: 'Referrals are not available right now'.tr);
    } else {
      body = ListView(padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 32), children: [
        LuxeHeroCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${'Invite a friend and get'.tr} ${i.reward['label'] ?? ''}', style: const TextStyle(fontFamily: Luxe.serif, fontSize: 17, height: 1.25, fontWeight: FontWeight.w600, color: Colors.white)),
            if (i.reward['friendLabel'] != null) ...[
              const SizedBox(height: 4),
              Text('${'Your friend gets'.tr} ${i.reward['friendLabel']}', style: const TextStyle(fontSize: 12, color: Luxe.mutedOnDark)),
            ],
            if (i.code != null) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .08), borderRadius: BorderRadius.circular(16), border: Border.all(color: Luxe.gold.withValues(alpha: .6))),
                child: SelectableText(i.code!, key: const Key('referralCode'), textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: const TextStyle(fontFamily: Luxe.serif, fontSize: 22, letterSpacing: 2, fontWeight: FontWeight.w600, color: Luxe.goldLight)),
              ),
            ],
            if (i.shareUrl != null) ...[
              const SizedBox(height: 14),
              LuxeButton(label: 'Share your link'.tr, icon: Icons.share_rounded, onPressed: () => SharePlus.instance.share(ShareParams(text: i.shareUrl!))),
            ],
          ]),
        ),
        const SizedBox(height: 16),
        LuxeSurface(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: IntrinsicHeight(
            child: Row(children: [
              _Stat('${i.stats['pending'] ?? 0}', 'Waiting'.tr),
              VerticalDivider(color: cs.outlineVariant, width: 1),
              _Stat('${i.stats['rewarded'] ?? 0}${i.stats['cap'] == null ? '' : ' / ${i.stats['cap']}'}', 'Rewarded'.tr),
            ]),
          ),
        ),
        if (!i.referredByAnyone) ...[
          const SizedBox(height: 22),
          Text('Have a referral code?'.tr, style: TextStyle(fontFamily: Luxe.serif, fontSize: 17, fontWeight: FontWeight.w600, color: cs.onSurface)),
          const SizedBox(height: 10),
          LuxeField(key: const Key('referralInput'), label: 'Code'.tr, controller: _code, errorText: _error, textInputAction: TextInputAction.done, onSubmitted: (_) => _busy ? null : _apply()),
          const SizedBox(height: 12),
          LuxeButton(label: 'Apply'.tr, style: LuxeButtonStyle.ghost, onPressed: _busy ? null : _apply),
        ],
      ]);
    }
    return Scaffold(appBar: CustomAppBarTwo(title: 'Invite friends'.tr), body: body);
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(value, style: TextStyle(fontFamily: Luxe.serif, fontSize: 22, fontWeight: FontWeight.w600, color: cs.onSurface)),
        const SizedBox(height: 2),
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
      ]),
    );
  }
}
