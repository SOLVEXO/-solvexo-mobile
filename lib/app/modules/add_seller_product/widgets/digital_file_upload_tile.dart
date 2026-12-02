import 'package:book_store_app/app/modules/add_seller_product/controllers/add_seller_product_controller.dart';
import 'package:book_store_app/core/design/luxe.dart';
import 'package:book_store_app/core/design/luxe_seller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Reusable tile for a single digital product file upload.
/// Used by both the Add and Edit product forms.
class DigitalFileUploadTile extends StatelessWidget {
  final DigitalFileEntry entry;
  final VoidCallback onPickFile;
  final VoidCallback onRemove;

  const DigitalFileUploadTile({
    super.key,
    required this.entry,
    required this.onPickFile,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    const ok = Color(0xFF17A07A);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              children: [
                // ── Upload area ─────────────────────────────────────────────
                Obx(() {
                  final uploading = entry.isUploading.value;
                  final uploaded = entry.isUploaded;
                  return Semantics(
                    button: true,
                    label: uploaded ? 'Replace file' : 'Upload file',
                    child: GestureDetector(
                      onTap: uploading ? null : onPickFile,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(minHeight: 48),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: uploaded ? ok.withValues(alpha: .08) : cs.surface,
                          borderRadius: BorderRadius.circular(17),
                          border: Border.all(color: uploaded ? ok.withValues(alpha: .4) : (uploading ? Luxe.gold : cs.outlineVariant)),
                        ),
                        child: uploading
                            ? const _UploadingRow()
                            : uploaded
                                ? _UploadedRow(entry: entry)
                                : const _IdleRow(),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                // ── Display name override ───────────────────────────────────
                SellerInput(controller: entry.nameCtrl, hintText: 'Display name (optional)'),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Semantics(
            button: true,
            label: 'Remove file',
            child: GestureDetector(
              onTap: onRemove,
              behavior: HitTestBehavior.opaque,
              child: const SizedBox(width: 44, height: 44, child: Icon(Icons.remove_circle_outline_rounded, size: 22, color: Color(0xFFDE4560))),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Sub-states ────────────────────────────────────────────────────────────────

class _IdleRow extends StatelessWidget {
  const _IdleRow();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(children: [
      const Icon(Icons.upload_file_rounded, size: 20, color: Luxe.goldDeep),
      const SizedBox(width: 10),
      Expanded(child: Text('Tap to upload file', style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant))),
    ]);
  }
}

class _UploadingRow extends StatelessWidget {
  const _UploadingRow();

  @override
  Widget build(BuildContext context) => const Row(children: [
        SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Luxe.goldDeep)),
        SizedBox(width: 12),
        Text('Uploading…', style: TextStyle(fontSize: 14, color: Luxe.goldDeep, fontWeight: FontWeight.w600)),
      ]);
}

class _UploadedRow extends StatelessWidget {
  final DigitalFileEntry entry;
  const _UploadedRow({required this.entry});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Obx(() => Row(
          children: [
            const Icon(Icons.check_circle_rounded, size: 20, color: Color(0xFF17A07A)),
            const SizedBox(width: 10),
            Expanded(child: Text(entry.fileName.value, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, color: cs.onSurface))),
            if (entry.displaySize.isNotEmpty) ...[
              const SizedBox(width: 6),
              Text(entry.displaySize, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ],
          ],
        ));
  }
}
