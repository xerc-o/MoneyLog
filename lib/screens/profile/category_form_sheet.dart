import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/enums.dart';
import '../../core/icons.dart';
import '../../core/theme.dart';
import '../../models/category_model.dart';
import '../../providers/app_providers.dart';

/// Form tambah / ubah kategori (ikon ungu). Mengembalikan kategori
/// yang tersimpan, atau `null` bila dibatalkan.
Future<CategoryModel?> showCategoryFormSheet(
  BuildContext context,
  WidgetRef ref, {
  required TransactionType type,
  CategoryModel? existing,
  String? initialName,
}) async {
  final ctrl = TextEditingController(text: existing?.name ?? initialName ?? '');
  var iconKey = existing?.iconKey ?? MoneyLogIcons.categoryKeys.first;

  final result = await showModalBottomSheet<CategoryModel>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetCtx) => StatefulBuilder(
      builder: (context, setModalState) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          4,
          16,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                existing == null
                    ? 'Kategori ${type.label.toLowerCase()} baru'
                    : 'Ubah kategori',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                autofocus: existing == null,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Nama kategori',
                  hintText: 'Contoh: Kopi, Bonus, Refreshing',
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Ikon',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: MoneyLogIcons.categoryKeys.map((k) {
                  final selected = iconKey == k;
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => setModalState(() => iconKey = k),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: selected
                            ? MoneyLogColors.primary
                            : MoneyLogColors.primaryTint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        MoneyLogIcons.fromKey(k),
                        color: selected ? Colors.white : MoneyLogColors.primary,
                        size: 20,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () async {
                  final name = ctrl.text.trim();
                  if (name.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Nama kategori tidak boleh kosong.'),
                      ),
                    );
                    return;
                  }
                  final CategoryModel saved;
                  if (existing == null) {
                    saved = await ref
                        .read(categoriesProvider.notifier)
                        .addCategory(
                          name: name,
                          type: type,
                          iconKey: iconKey,
                          colorHex: '#280155',
                        );
                  } else {
                    saved = existing.copyWith(
                      name: name,
                      iconKey: iconKey,
                      colorHex: '#280155',
                      isArchived: false,
                    );
                    await ref
                        .read(categoriesProvider.notifier)
                        .updateCategory(saved);
                  }
                  if (sheetCtx.mounted) Navigator.pop(sheetCtx, saved);
                },
                child: Text(
                  existing == null ? 'Simpan kategori' : 'Simpan perubahan',
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  ctrl.dispose();
  return result;
}
