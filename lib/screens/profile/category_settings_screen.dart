import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/enums.dart';
import '../../core/icons.dart';
import '../../core/theme.dart';
import '../../models/category_model.dart';
import '../../providers/app_providers.dart';

class CategorySettingsScreen extends ConsumerStatefulWidget {
  const CategorySettingsScreen({super.key});

  @override
  ConsumerState<CategorySettingsScreen> createState() =>
      _CategorySettingsScreenState();
}

class _CategorySettingsScreenState
    extends ConsumerState<CategorySettingsScreen> {
  TransactionType _type = TransactionType.expense;

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(categoriesProvider).valueOrNull ?? [];
    final active =
        all.where((c) => c.type == _type && !c.isArchived).toList();
    final archived =
        all.where((c) => c.type == _type && c.isArchived).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola kategori')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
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
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                if (active.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(18),
                    child: Text('Belum ada kategori aktif.'),
                  ),
                for (var i = 0; i < active.length; i++) ...[
                  Builder(builder: (context) {
                    final cat = active[i];
                    return ListTile(
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: MoneyLogColors.primarySoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          MoneyLogIcons.fromKey(cat.iconKey),
                          color: MoneyLogColors.primary,
                          size: 23,
                        ),
                      ),
                      title: Text(
                        cat.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: cat.isDefault
                          ? const Text(
                              'Bawaan',
                              style: TextStyle(fontSize: 12),
                            )
                          : null,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Ubah kategori',
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () =>
                                _showAddDialog(context, existing: cat),
                          ),
                          IconButton(
                            tooltip: 'Hapus / arsipkan',
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () async {
                              final ok = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Hapus kategori?'),
                                  content: const Text(
                                    'Kategori ini tidak akan muncul lagi saat mencatat. Bila sudah pernah dipakai, ia diarsipkan agar riwayat tetap aman.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: const Text('Batal'),
                                    ),
                                    FilledButton(
                                      style: FilledButton.styleFrom(
                                        backgroundColor:
                                            MoneyLogColors.expense,
                                        minimumSize: const Size(100, 42),
                                      ),
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      child: const Text('Hapus'),
                                    ),
                                  ],
                                ),
                              );
                              if (ok != true) return;
                              final isArchived = await ref
                                  .read(categoriesProvider.notifier)
                                  .deleteOrArchive(cat.id);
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
                            },
                          ),
                        ],
                      ),
                    );
                  }),
                  if (i != active.length - 1) const Divider(indent: 64),
                ],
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
                      leading: Icon(
                        MoneyLogIcons.fromKey(archived[i].iconKey),
                        color: MoneyLogColors.textMuted,
                      ),
                      title: Text(archived[i].name),
                      trailing: TextButton(
                        onPressed: () {
                          ref
                              .read(categoriesProvider.notifier)
                              .updateCategory(archived[i].copyWith(isArchived: false));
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

  Future<void> _showAddDialog(
    BuildContext context, {
    CategoryModel? existing,
  }) async {
    final ctrl = TextEditingController(text: existing?.name ?? '');
    var iconKey = existing?.iconKey ?? MoneyLogIcons.categoryKeys.first;
    var colorHex = existing?.colorHex ?? '#280155';

    await showModalBottomSheet<void>(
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
                      ? 'Tambah kategori ${_type.label.toLowerCase()}'
                      : 'Ubah kategori',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ctrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Nama kategori',
                    hintText: 'Contoh: Kopi, Bonus, Investasi',
                  ),
                ),
                const SizedBox(height: 12),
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
                          size: 23,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: MoneyLogColors.paletteHex.take(8).map((hex) {
                    final c = MoneyLogColors.fromHex(hex);
                    final selected = colorHex == hex;
                    return InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => setModalState(() => colorHex = hex),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: selected
                              ? Border.all(color: Colors.black, width: 2.2)
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () async {
                    final name = ctrl.text.trim();
                    if (name.isEmpty) return;
                    if (existing == null) {
                      await ref.read(categoriesProvider.notifier).addCategory(
                            name: name,
                            type: _type,
                            iconKey: iconKey,
                            colorHex: colorHex,
                          );
                    } else {
                      await ref.read(categoriesProvider.notifier).updateCategory(
                            existing.copyWith(
                              name: name,
                              iconKey: iconKey,
                              colorHex: colorHex,
                            ),
                          );
                    }
                    if (sheetCtx.mounted) Navigator.pop(sheetCtx);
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
  }
}
