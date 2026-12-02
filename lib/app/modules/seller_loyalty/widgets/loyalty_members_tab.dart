import 'package:book_store_app/app/modules/seller/widgets/screen_states.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/app/components/custom_refresh_wrapper.dart';
import 'package:book_store_app/app/data/models/loyalty/loyalty_member_model.dart';
import 'package:book_store_app/app/modules/seller_loyalty/controllers/seller_loyalty_controller.dart';
import 'package:book_store_app/app/modules/seller_loyalty/widgets/loyalty_shimmer.dart';
import 'package:book_store_app/core/theme/base_shadows.dart';
import 'package:book_store_app/core/theme/base_spacing.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class LoyaltyMembersTab extends StatelessWidget {
  final SellerLoyaltyController controller;
  const LoyaltyMembersTab({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoadingMembers.value) return const LoyaltyShimmer();

      if (controller.members.isEmpty) {
        return EmptyMessage(icon: Icons.groups_outlined, title: 'No loyalty members yet', body: 'Members appear automatically once buyers start earning points.');
      }

      return CustomRefreshWrapper(
        onRefresh: controller.loadMembers,
        child: ListView.separated(
          padding: EdgeInsets.all(BaseSpacing.md),
          itemCount: controller.members.length,
          separatorBuilder: (_, __) => SizedBox(height: BaseSpacing.sm),
          itemBuilder: (_, i) {
            final member = controller.members[i];
            return _MemberCard(
              member: member,
              onTap: () => _openMemberSheet(context, member),
            );
          },
        ),
      );
    });
  }

  void _openMemberSheet(BuildContext context, LoyaltyMemberModel member) {
    Get.bottomSheet(
      _MemberDetailSheet(controller: controller, member: member),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}

class _MemberCard extends StatelessWidget {
  final LoyaltyMemberModel member;
  final VoidCallback onTap;
  const _MemberCard({required this.member, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final initials = member.userName.trim().isNotEmpty
        ? member.userName.trim()[0].toUpperCase()
        : '?';
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(BaseSpacing.sm + 2),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(BaseRadius.lg),
          boxShadow: BaseShadows.forLevel(BaseElevation.level1),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Luxe.brand.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(initials, style: TextStyle(color: Luxe.brand, fontSize: 14, fontWeight: FontWeight.bold)),
            ),
            SizedBox(width: BaseSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(member.userName, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.w700)),
                  if (member.currentTier != null)
                    Text(member.currentTier!, style: TextStyle(color: Luxe.brand, fontSize: 12, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${member.pointsBalance}', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14, fontWeight: FontWeight.w800)),
                Text('points', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MemberDetailSheet extends StatefulWidget {
  final SellerLoyaltyController controller;
  final LoyaltyMemberModel member;
  const _MemberDetailSheet({required this.controller, required this.member});

  @override
  State<_MemberDetailSheet> createState() => _MemberDetailSheetState();
}

class _MemberDetailSheetState extends State<_MemberDetailSheet> {
  List<LoyaltyTransactionModel>? _transactions;

  @override
  void initState() {
    super.initState();
    widget.controller.getMemberTransactions(widget.member.id).then((t) {
      if (mounted) setState(() => _transactions = t);
    });
  }

  void _showAwardDialog() {
    final pointsCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String type = 'adjustment';

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setSheetState) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(
            BaseSpacing.lg,
            BaseSpacing.md,
            BaseSpacing.lg,
            MediaQuery.of(context).viewInsets.bottom + BaseSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Award or Deduct Points', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 13, fontWeight: FontWeight.bold)),
              SizedBox(height: BaseSpacing.md),
              LuxeField(
                label: 'Points (negative to deduct)',
                controller: pointsCtrl,
                
                keyboardType: const TextInputType.numberWithOptions(
                  signed: true,
                ),
              ),
              SizedBox(height: BaseSpacing.sm),
              LuxeField(
                label: 'Reason',
                controller: descCtrl,
                
              ),
              SizedBox(height: BaseSpacing.sm),
              Wrap(
                spacing: BaseSpacing.xs,
                children: ['adjustment', 'birthday', 'referral'].map((t) {
                  final selected = type == t;
                  return ChoiceChip(
                    label: Text(t, style: TextStyle(fontSize: 14)),
                    selected: selected,
                    onSelected: (_) => setSheetState(() => type = t),
                    selectedColor: Luxe.brand.withOpacity(0.15),
                  );
                }).toList(),
              ),
              SizedBox(height: BaseSpacing.md),
              GestureDetector(
                onTap: () async {
                  final points = int.tryParse(pointsCtrl.text.trim());
                  final desc = descCtrl.text.trim();
                  if (points == null || points == 0 || desc.isEmpty) return;
                  final ok = await widget.controller.awardPoints(
                    widget.member.id,
                    points: points,
                    type: type,
                    description: desc,
                  );
                  if (ok) Get.back();
                },
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 48),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Luxe.brand,
                    borderRadius: BorderRadius.circular(BaseRadius.md),
                  ),
                  child: Text('Apply', style: TextStyle(color: Theme.of(context).colorScheme.surface, fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: BaseSpacing.sm),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(BaseSpacing.lg),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.member.userName, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 15, fontWeight: FontWeight.bold)),
                      Text('${widget.member.pointsBalance} points · ${widget.member.lifetimePoints} lifetime', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: _showAwardDialog,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: BaseSpacing.sm,
                      vertical: BaseSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: Luxe.brand.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(BaseRadius.pill),
                    ),
                    child: Text('Award Points', style: TextStyle(color: Luxe.brand, fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _transactions == null
                ? const Center(child: CircularProgressIndicator())
                : _transactions!.isEmpty
                ? Center(
                    child: Text('No transaction history yet', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12, fontWeight: FontWeight.w600)),
                  )
                : ListView.separated(
                    padding: EdgeInsets.symmetric(horizontal: BaseSpacing.lg),
                    itemCount: _transactions!.length,
                    separatorBuilder: (_, __) =>
                        Divider(height: 1, color: Theme.of(context).colorScheme.outlineVariant),
                    itemBuilder: (_, i) {
                      final tx = _transactions![i];
                      final positive = tx.points >= 0;
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: BaseSpacing.sm),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(tx.description ?? tx.type, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.w600)),
                                  if (tx.createdAt != null)
                                    Text(DateFormat(
                                        'MMM d, yyyy · h:mm a',
                                      ).format(tx.createdAt!.toLocal()), style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                            Text('${positive ? '+' : ''}${tx.points}', style: TextStyle(color: positive
                                  ? const Color(0xFF17A07A)
                                  : Theme.of(context).colorScheme.error, fontSize: 14, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
