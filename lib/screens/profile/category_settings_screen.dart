import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/enums.dart';
import '../../core/icons.dart';
import '../../core/theme.dart';
import '../../models/category_model.dart';
import '../../providers/app_providers.dart';
import 'category_form_sheet.dart';

class CategorySettingsScreen extends ConsumerStatefulWidget {
  const CategorySettingsScreen({super.key, this.initialType});

  final TransactionType? initialType;

  @override
  ConsumerState<CategorySettingsScreen> createState() =>
      _CategorySettingsScreenState();
}

class _CategorySettingsScreenState
    extends ConsumerState<CategorySettingsScreen> {
  late TransactionType _type;

  @override
  void initState() {
    super.initState();
    _type = widget.initialType ?? TransactionType.expense;
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(categoriesProvider).valueOrNull ?? [];
    final active = all.where((c) => c.type == _type && !c.isArchived).toList();
    final archived = all.where((c) => c.type == _type && c.isArchived).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola kategori')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showCategoryFormSheet(context, ref, type: _type),
        backgroundColor: MoneyLogColors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah kategori'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          SegmentedButton<TransactionType>(
            segments: const [
              ButtonSegment(
                value: TransactionType.expense,
                label: Text('Pengeluaran'),
              ),
              ButtonSegment(
                value: TransactionType.income,
                label: Text('Pemasukan'),
              ),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SizedBox(height: 10),
          const Text(
            'Ketuk untuk ubah nama/ikon, tahan & geser ≡ untuk mengatur '
            'urutan, ikon tong sampah untuk hapus/arsip.',
            style: TextStyle(
              fontSize: 12.5,
              color: MoneyLogColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                if (active.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(18),
                    child: Text('Belum ada kategori aktif.'),
                  )
                else
                  ReorderableListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    buildDefaultDragHandles: false,
                    itemCount: active.length,
                    onReorder: (oldIndex, newIndex) {
                      final reordered = [...active];
                      if (newIndex > oldIndex) newIndex--;
                      final moved = reordered.removeAt(oldIndex);
                      reordered.insert(newIndex, moved);
                      ref
                          .read(categoriesProvider.notifier)
                          .reorderCategories(reordered);
                    },
                    itemBuilder: (context, i) {
                      final cat = active[i];
                      const color = MoneyLogColors.primary;
                      return Column(
                        key: ValueKey(cat.id),
                        children: [
                          ListTile(
                            onTap: () => showCategoryFormSheet(
                              context,
                              ref,
                              type: _type,
                              existing: cat,
                            ),
                            onLongPress: () => _showCategoryMenu(context, cat),
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: MoneyLogColors.alpha(color, 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: MoneyLogIcons.widget(
                                cat.iconKey,
                                color: color,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              cat.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              cat.isDefault ? 'Bawaan' : 'Kustom',
                              style: const TextStyle(fontSize: 12),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Ubah kategori',
                                  icon:
                                      const Icon(Icons.edit_outlined, size: 20),
                                  onPressed: () => showCategoryFormSheet(
                                    context,
                                    ref,
                                    type: _type,
                                    existing: cat,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Hapus / arsipkan',
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 20,
                                  ),
                                  onPressed: () => _confirmDelete(context, cat),
                                ),
                                ReorderableDragStartListener(
                                  index: i,
                                  child: const Padding(
                                    padding: EdgeInsets.all(6),
                                    child: Icon(
                                      Icons.drag_handle_rounded,
                                      color: MoneyLogColors.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (i != active.length - 1)
                            const Divider(indent: 64, height: 1),
                        ],
                      );
                    },
                  ),
              ],
            ),
          ),
          if (archived.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text(
              'Diarsipkan',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
                color: MoneyLogColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < archived.length; i++) ...[
                    ListTile(
                      leading: MoneyLogIcons.widget(
                        archived[i].iconKey,
                        color: MoneyLogColors.primary,
                      ),
                      title: Text(archived[i].name),
                      trailing: TextButton(
                        onPressed: () {
                          ref.read(categoriesProvider.notifier).updateCategory(
                                archived[i].copyWith(isArchived: false),
                              );
                        },
                        child: const Text('Aktifkan'),
                      ),
                    ),
                    if (i != archived.length - 1) const Divider(),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showCategoryMenu(
    BuildContext context,
    CategoryModel cat,
  ) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.edit_outlined,
                color: MoneyLogColors.primary,
              ),
              title: Text('Ubah "${cat.name}"'),
              onTap: () => Navigator.pop(context, 'edit'),
            ),
            ListTile(
              leading: const Icon(
                Icons.copy_rounded,
                color: MoneyLogColors.primary,
              ),
              title: const Text('Duplikat kategori'),
              onTap: () => Navigator.pop(context, 'duplicate'),
            ),
            ListTile(
              leading: const Icon(
                Icons.archive_outlined,
                color: MoneyLogColors.primary,
              ),
              title: const Text('Arsipkan'),
              subtitle: const Text('Sembunyikan dari pilihan, riwayat aman'),
              onTap: () => Navigator.pop(context, 'archive'),
            ),
            ListTile(
              leading: const Icon(
                Icons.delete_outline_rounded,
                color: MoneyLogColors.expense,
              ),
              title: const Text('Hapus'),
              onTap: () => Navigator.pop(context, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted || action == null) return;
    switch (action) {
      case 'edit':
        await showCategoryFormSheet(context, ref, type: _type, existing: cat);
      case 'duplicate':
        await ref.read(categoriesProvider.notifier).duplicateCategory(cat);
      case 'archive':
        await ref
            .read(categoriesProvider.notifier)
            .updateCategory(cat.copyWith(isArchived: true));
      case 'delete':
        await _confirmDelete(context, cat);
    }
  }

  Future<void> _confirmDelete(BuildContext context, CategoryModel cat) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus kategori?'),
        content: const Text(
          'Kategori ini tidak akan muncul lagi saat mencatat. Bila sudah '
          'pernah dipakai, ia diarsipkan agar riwayat tetap aman.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: MoneyLogColors.expense,
              minimumSize: const Size(100, 42),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final isArchived =
        await ref.read(categoriesProvider.notifier).deleteOrArchive(cat.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isArchived
              ? 'Kategori diarsipkan. Transaksi lama tetap aman.'
              : 'Kategori dihapus.',
        ),
      ),
    );
  }
}
