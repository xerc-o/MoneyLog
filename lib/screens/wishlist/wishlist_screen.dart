import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/enums.dart';
import '../../core/icons.dart';
import '../../core/money.dart';
import '../../core/theme.dart';
import '../../models/wishlist_model.dart';
import '../../providers/app_providers.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(wishlistsProvider).valueOrNull ?? [];
    final active = items.where((w) => !w.isAchieved).toList();
    final achieved = items.where((w) => w.isAchieved).toList();
    final totalSaved = active.fold<int>(0, (s, w) => s + w.savedAmount);
    final totalTarget = active.fold<int>(0, (s, w) => s + w.targetAmount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wishlist'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context, ref),
        backgroundColor: MoneyLogColors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah target'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [MoneyLogColors.primary, MoneyLogColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dana terkumpul di wishlist aktif',
                  style: TextStyle(color: Colors.white70, fontSize: 12.5),
                ),
                const SizedBox(height: 6),
                Text(
                  Money.format(totalSaved),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  totalTarget == 0
                      ? 'Yuk buat target impian pertamamu!'
                      : 'dari total target ${Money.format(totalTarget)} (${active.length} target aktif)',
                  style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (active.isEmpty && achieved.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.star_outline_rounded,
                      size: 40,
                      color: MoneyLogColors.textMuted,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Belum ada wishlist',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Tulis barang, liburan, atau tujuan yang ingin kamu wujudkan sebagai motivasi menabung.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: MoneyLogColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (active.isNotEmpty) ...[
            const Text(
              'Sedang dikumpulkan',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            for (final item in active) ...[
              _WishlistCard(
                item: item,
                onAddSaving: () => _adjustDialog(context, ref, item, isAdd: true),
                onWithdraw: () => _adjustDialog(context, ref, item, isAdd: false),
                onEdit: () => _openForm(context, ref, existing: item),
                onToggleAchieved: () =>
                    ref.read(wishlistsProvider.notifier).toggleAchieved(item),
                onDelete: () => _confirmDelete(context, ref, item),
              ),
              const SizedBox(height: 12),
            ],
          ],
          if (achieved.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text(
              'Sudah terwujud',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            for (final item in achieved) ...[
              _WishlistCard(
                item: item,
                onAddSaving: () => _adjustDialog(context, ref, item, isAdd: true),
                onWithdraw: () => _adjustDialog(context, ref, item, isAdd: false),
                onEdit: () => _openForm(context, ref, existing: item),
                onToggleAchieved: () =>
                    ref.read(wishlistsProvider.notifier).toggleAchieved(item),
                onDelete: () => _confirmDelete(context, ref, item),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ],
      ),
    );
  }

  Future<void> _adjustDialog(
    BuildContext context,
    WidgetRef ref,
    WishlistModel item, {
    required bool isAdd,
  }) async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isAdd ? 'Setor ke "${item.title}"' : 'Tarik dari "${item.title}"'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [RupiahInputFormatter()],
          decoration: InputDecoration(
            labelText: 'Nominal',
            prefixText: 'Rp ',
            helperText: isAdd
                ? 'Setoran diambil dari Dana Simpan.'
                : 'Saldo akan dikembalikan ke Dana Simpan.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(100, 42)),
            onPressed: () => Navigator.pop(context, true),
            child: Text(isAdd ? 'Setor' : 'Tarik'),
          ),
        ],
      ),
    );
    if (ok != true) {
      ctrl.dispose();
      return;
    }
    final amount = Money.parse(ctrl.text);
    ctrl.dispose();
    if (amount <= 0) return;

    final saved = await ref
        .read(wishlistsProvider.notifier)
        .adjustSavedAmount(item, isAdd ? amount : -amount);
    if (!saved && context.mounted) {
      final balance = ref.read(balanceSummaryProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isAdd
                ? 'Dana Simpan tidak mencukupi. Sisa ${Money.format(balance.savingsBalance)}.'
                : 'Nominal penarikan melebihi dana wishlist.',
          ),
        ),
      );
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    WishlistModel item,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus wishlist?'),
        content: Text(
          '"${item.title}" akan dihapus. Sisa dananya akan dikembalikan ke Dana Simpan.',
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
    if (ok == true) {
      await ref.read(wishlistsProvider.notifier).deleteWishlist(item.id);
    }
  }

  Future<void> _openForm(
    BuildContext context,
    WidgetRef ref, {
    WishlistModel? existing,
  }) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final targetCtrl = TextEditingController(
      text: existing != null
          ? Money.format(existing.targetAmount, withSymbol: false)
          : '',
    );
    final savedCtrl = TextEditingController(
      text: existing != null && existing.savedAmount > 0
          ? Money.format(existing.savedAmount, withSymbol: false)
          : '',
    );
    final noteCtrl = TextEditingController(text: existing?.note ?? '');
    var priority = existing?.priority ?? WishlistPriority.medium;
    var iconKey = existing?.iconKey ?? 'star';
    var colorHex = existing?.colorHex ?? '#280155';
    DateTime? targetDate = existing?.targetDate != null
        ? Money.parseIsoDate(existing!.targetDate!)
        : null;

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
                  existing == null ? 'Wishlist baru' : 'Ubah wishlist',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: titleCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Nama impian / barang',
                    hintText: 'Contoh: Laptop baru, Liburan Bali',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: targetCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [RupiahInputFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Target harga',
                    prefixText: 'Rp ',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: savedCtrl,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: existing == null
                        ? 'Setoran awal'
                        : 'Sudah terkumpul',
                    prefixText: 'Rp ',
                    helperText: existing == null
                        ? 'Buat target terlebih dahulu, lalu setor dari Dana Simpan.'
                        : 'Gunakan tombol Setor atau Tarik untuk mengubah jumlah.',
                  ),
                ),
                const SizedBox(height: 12),
                SegmentedButton<WishlistPriority>(
                  segments: const [
                    ButtonSegment(value: WishlistPriority.high, label: Text('Tinggi')),
                    ButtonSegment(value: WishlistPriority.medium, label: Text('Sedang')),
                    ButtonSegment(value: WishlistPriority.low, label: Text('Rendah')),
                  ],
                  selected: {priority},
                  onSelectionChanged: (s) =>
                      setModalState(() => priority = s.first),
                ),
                const SizedBox(height: 12),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: targetDate ?? DateTime.now().add(const Duration(days: 90)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                    );
                    if (picked != null) {
                      setModalState(() => targetDate = picked);
                    }
                  },
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Target tanggal (opsional)',
                      prefixIcon: const Icon(Icons.event_rounded, size: 19),
                      suffixIcon: targetDate != null
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () =>
                                  setModalState(() => targetDate = null),
                            )
                          : null,
                    ),
                    child: Text(
                      targetDate == null
                          ? 'Belum ditentukan'
                          : Money.formatTanggalSingkat(targetDate!),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Ikon & warna',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: MoneyLogIcons.wishlistKeys.map((k) {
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
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: MoneyLogColors.paletteHex.take(7).map((hex) {
                    final c = MoneyLogColors.fromHex(hex);
                    final selected = colorHex == hex;
                    return InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => setModalState(() => colorHex = hex),
                      child: Container(
                        width: 30,
                        height: 30,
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
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Catatan motivasi (opsional)',
                    hintText: 'Contoh: Biar kerja makin lancar',
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () async {
                    final title = titleCtrl.text.trim();
                    final target = Money.parse(targetCtrl.text);
                    if (title.isEmpty || target <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Isi nama dan target harga lebih dari 0.'),
                        ),
                      );
                      return;
                    }
                    final isoDate =
                        targetDate != null ? Money.toIsoDate(targetDate!) : null;
                    if (existing == null) {
                      await ref.read(wishlistsProvider.notifier).addWishlist(
                            title: title,
                            targetAmount: target,
                            initialSaved: 0,
                            priority: priority,
                            targetDate: isoDate,
                            iconKey: iconKey,
                            colorHex: colorHex,
                            note: noteCtrl.text.trim(),
                          );
                    } else {
                      await ref.read(wishlistsProvider.notifier).updateWishlist(
                            existing.copyWith(
                              title: title,
                              targetAmount: target,
                              savedAmount: existing.savedAmount,
                              priority: priority,
                              targetDate: isoDate,
                              clearTargetDate: isoDate == null,
                              iconKey: iconKey,
                              colorHex: colorHex,
                              note: noteCtrl.text.trim(),
                            ),
                          );
                    }
                    if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                  },
                  child: Text(existing == null ? 'Simpan wishlist' : 'Simpan perubahan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    titleCtrl.dispose();
    targetCtrl.dispose();
    savedCtrl.dispose();
    noteCtrl.dispose();
  }
}

class _WishlistCard extends StatelessWidget {
  const _WishlistCard({
    required this.item,
    required this.onAddSaving,
    required this.onWithdraw,
    required this.onEdit,
    required this.onToggleAchieved,
    required this.onDelete,
  });

  final WishlistModel item;
  final VoidCallback onAddSaving;
  final VoidCallback onWithdraw;
  final VoidCallback onEdit;
  final VoidCallback onToggleAchieved;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final color = MoneyLogColors.fromHex(item.colorHex);
    final pct = (item.progress * 100).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: MoneyLogColors.alpha(color, 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    item.isAchieved
                        ? Icons.check_circle_rounded
                        : MoneyLogIcons.fromKey(item.iconKey),
                    color: color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          'Prioritas ${item.priority.label}',
                          if (item.targetDate != null)
                            'Target ${Money.formatTanggalSingkat(Money.parseIsoDate(item.targetDate!))}',
                        ].join(' • '),
                        style: const TextStyle(
                          fontSize: 12,
                          color: MoneyLogColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        onEdit();
                      case 'toggle':
                        onToggleAchieved();
                      case 'delete':
                        onDelete();
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Text('Ubah')),
                    PopupMenuItem(
                      value: 'toggle',
                      child: Text(
                        item.isAchieved ? 'Jadikan aktif lagi' : 'Tandai terwujud',
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        'Hapus',
                        style: TextStyle(color: MoneyLogColors.expense),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (item.note.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                item.note,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: MoneyLogColors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${Money.format(item.savedAmount)} / ${Money.format(item.targetAmount)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                ),
                Text(
                  '$pct%',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: item.progress,
                minHeight: 8,
                backgroundColor: MoneyLogColors.primarySoft,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.isAchieved
                        ? 'Selamat! Target ini sudah terwujud.'
                        : 'Kurang ${Money.format(item.remaining)} lagi',
                    style: const TextStyle(
                      fontSize: 12,
                      color: MoneyLogColors.textSecondary,
                    ),
                  ),
                ),
                if (!item.isAchieved) ...[
                  TextButton(
                    onPressed: item.savedAmount > 0 ? onWithdraw : null,
                    child: const Text('Tarik'),
                  ),
                  FilledButton.tonal(
                    style: FilledButton.styleFrom(
                      backgroundColor: MoneyLogColors.primarySoft,
                      foregroundColor: MoneyLogColors.primary,
                      minimumSize: const Size(76, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    onPressed: onAddSaving,
                    child: const Text('Setor'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
