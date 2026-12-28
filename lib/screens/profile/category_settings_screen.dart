import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/enums.dart';
import '../../core/icons.dart';
import '../../core/theme.dart';
import '../../providers/app_providers.dart';
import 'category_form_sheet.dart';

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
                  Builder(
                    builder: (context) {
                      final cat = active[i];
                      const color = MoneyLogColors.primary;
                      return ListTile(
                        onTap: () => showCategoryFormSheet(
                          context,
                          ref,
                          type: _type,
                          existing: cat,
                        ),
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: MoneyLogColors.alpha(color, 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            MoneyLogIcons.fromKey(cat.iconKey),
                            color: color,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          cat.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          cat.isDefault
                              ? 'Bawaan • ketuk untuk ubah'
                              : 'Ketuk untuk ubah',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: IconButton(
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
                                      backgroundColor: MoneyLogColors.expense,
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
                      );
                    },
                  ),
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
                        color: MoneyLogColors.primary,
                      ),
                      title: Text(archived[i].name),
                      trailing: TextButton(
                        onPressed: () {
                          ref
                              .read(categoriesProvider.notifier)
                              .updateCategory(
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
}
