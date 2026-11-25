import 'package:book_store_app/app/components/buyer_states.dart';
import 'package:book_store_app/app/data/repositories/children_repository.dart';
import 'package:book_store_app/app/modules/children/controllers/children_controller.dart';
import 'package:book_store_app/app/modules/seller/utils/publish_rules.dart';
import 'package:book_store_app/app/components/custom_app_bar_two.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_commerce.dart';
import 'package:book_store_app/core/design/luxe_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// My children (B4): list, add, edit, delete.
class ChildrenView extends GetView<ChildrenController> {
  const ChildrenView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarTwo(title: 'My children'),
      floatingActionButton: Obx(() => controller.isLoading.value || controller.failed.value
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(bottom: 90),
              child: LuxeButton(
                key: const Key('addChild'),
                label: '${'Add child'.tr} (${controller.children.length}/${controller.limit.value})',
                icon: Icons.add_rounded,
                expand: false,
                onPressed: controller.atLimit
                    ? () => Get.snackbar('My children'.tr, '${'You can save up to'.tr} ${controller.limit.value}')
                    : () => ChildForm.open(controller),
              ),
            )),
      body: Obx(() {
        if (controller.isLoading.value) return const BuyerSkeleton(rows: 3);
        if (controller.failed.value) return BuyerError(message: 'Could not load your children.'.tr, onRetry: controller.load);
        if (controller.children.isEmpty) {
          return BuyerEmpty(
            icon: Icons.child_care_outlined,
            title: 'No children added yet'.tr,
            body: 'Add a child to see books and courses for their class.'.tr,
          );
        }
        final cs = Theme.of(context).colorScheme;
        return ListView(padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 110), children: [
          // Limit meter: count / limit from the entitlements (server values).
          LuxeRise(
            child: LuxeSurface(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text('${controller.children.length} / ${controller.limit.value}', style: TextStyle(fontFamily: Luxe.serif, fontSize: 22, fontWeight: FontWeight.w600, color: cs.onSurface)),
                  const SizedBox(width: 8),
                  Text('children'.tr, style: TextStyle(color: cs.onSurfaceVariant)),
                ]),
                const SizedBox(height: 8),
                LuxeProgressBar(value: controller.limit.value == 0 ? 0 : controller.children.length / controller.limit.value),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          for (final c in controller.children)
            Container(
              key: Key('child_${c.id}'),
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 4, 12),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: cs.outlineVariant.withValues(alpha: .7)),
              ),
              child: Row(children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(gradient: Luxe.goldGradient, borderRadius: BorderRadius.circular(15)),
                  alignment: Alignment.center,
                  child: Text(c.name.isEmpty ? '?' : c.name.characters.first.toUpperCase(), style: const TextStyle(fontFamily: Luxe.serif, fontSize: 20, fontWeight: FontWeight.w600, color: Luxe.onGold)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(c.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: cs.onSurface)),
                    const SizedBox(height: 6),
                    Wrap(spacing: 6, runSpacing: 4, children: [
                      if (c.gradeLabel != null) LuxeBadge(PublishRules.classLabel(c.gradeLabel), tone: LuxeTone.blue),
                      if (c.age != null) LuxeBadge('${'Age'.tr} ${c.age}', tone: LuxeTone.muted),
                      for (final sub in c.subjects) LuxeBadge(sub, tone: LuxeTone.gold),
                    ]),
                  ]),
                ),
                PopupMenuButton<String>(
                  style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
                  onSelected: (v) async {
                    if (v == 'edit') return ChildForm.open(controller, child: c);
                    final ok = await Get.dialog<bool>(AlertDialog(
                      title: Text('Remove this child?'.tr),
                      actions: [
                        TextButton(onPressed: () => Get.back(result: false), child: Text('Cancel'.tr)),
                        FilledButton(onPressed: () => Get.back(result: true), child: Text('Remove'.tr)),
                      ],
                    ));
                    if (ok == true) await controller.remove(c);
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'edit', child: Text('Edit'.tr)),
                    PopupMenuItem(value: 'delete', child: Text('Remove'.tr)),
                  ],
                ),
              ]),
            ),
        ]);
      }),
    );
  }
}

class ChildForm extends StatefulWidget {
  const ChildForm({super.key, required this.controller, this.child});
  final ChildrenController controller;
  final Child? child;

  static Future<void> open(ChildrenController c, {Child? child}) => Get.bottomSheet(
        ChildForm(controller: c, child: child),
        isScrollControlled: true,
        backgroundColor: Get.theme.colorScheme.surface,
      );

  @override
  State<ChildForm> createState() => _ChildFormState();
}

class _ChildFormState extends State<ChildForm> {
  late final _name = TextEditingController(text: widget.child?.name ?? '');
  late final _age = TextEditingController(text: widget.child?.age?.toString() ?? '');
  late final _subjects = TextEditingController(text: widget.child?.subjects.join(', ') ?? '');
  late String? _class = PublishRules.knownClass(widget.child?.gradeLabel);
  Map<String, String> _errors = {};

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _subjects.dispose();
    super.dispose();
  }

  List<String> get _subjectList => _subjects.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

  Future<void> _save() async {
    final e = ChildrenController.validate(name: _name.text, gradeLabel: _class, age: _age.text, subjects: _subjectList);
    setState(() => _errors = e);
    if (e.isNotEmpty) return;
    final ok = await widget.controller.save(Child(
      id: widget.child?.id ?? '',
      name: _name.text,
      gradeLabel: _class,
      age: int.tryParse(_age.text.trim()),
      subjects: _subjectList,
    ));
    if (ok && mounted) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.child == null ? 'Add child'.tr : 'Edit child'.tr, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          TextField(
            key: const Key('childName'),
            controller: _name,
            maxLength: 60,
            decoration: InputDecoration(labelText: '${'Name'.tr} *', errorText: _errors['name'], border: const OutlineInputBorder()),
          ),
          DropdownButtonFormField<String>(
            key: const Key('childClass'),
            initialValue: _class,
            decoration: InputDecoration(labelText: '${'Class'.tr} *', errorText: _errors['class'], border: const OutlineInputBorder()),
            items: [for (final c in kClassLevels) DropdownMenuItem(value: c.slug, child: Text(c.label))],
            onChanged: (v) => setState(() => _class = v),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('childAge'),
            controller: _age,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: 'Age (optional)'.tr, errorText: _errors['age'], border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('childSubjects'),
            controller: _subjects,
            decoration: InputDecoration(
              labelText: 'Subjects (optional)'.tr,
              helperText: 'Separate with commas, up to 10'.tr,
              errorText: _errors['subjects'],
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Obx(() => FilledButton(
                key: const Key('childSave'),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: widget.controller.saving.value ? null : _save,
                child: Text('Save'.tr),
              )),
        ]),
      ),
    );
  }
}
