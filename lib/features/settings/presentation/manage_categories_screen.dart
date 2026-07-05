import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/custom_toast.dart';
import '../../tracking/providers/tracking_provider.dart';
import '../../../models/category.dart';

class ManageCategoriesScreen extends ConsumerStatefulWidget {
  const ManageCategoriesScreen({super.key});

  @override
  ConsumerState<ManageCategoriesScreen> createState() => _ManageCategoriesScreenState();
}

class _ManageCategoriesScreenState extends ConsumerState<ManageCategoriesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddEditDialog([AppCategory? category]) {
    final nameCtrl = TextEditingController(text: category?.name ?? '');
    String type = category?.type ?? (_tabController.index == 0 ? 'expense' : 'income');
    String icon = category?.icon ?? 'shopping_bag';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.cardBg,
          title: Text(category == null ? 'Tambah Kategori' : 'Edit Kategori', style: const TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Nama Kategori',
                  labelStyle: TextStyle(color: AppTheme.colorIceBlue),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.colorIceBlue)),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.colorVibrantBlue)),
                ),
              ),
              if (category == null) ...[
                const SizedBox(height: 16),
                // Type Selector (Income/Expense)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Tipe:', style: TextStyle(color: AppTheme.colorIceBlue)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ChoiceChip(
                          label: const Text('Pengeluaran'),
                          selected: type == 'expense',
                          onSelected: (selected) {
                            if (selected) setDialogState(() => type = 'expense');
                          },
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Pemasukan'),
                          selected: type == 'income',
                          onSelected: (selected) {
                            if (selected) setDialogState(() => type = 'income');
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal', style: TextStyle(color: AppTheme.colorIceBlue)),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameCtrl.text.trim();
                if (name.isNotEmpty) {
                  if (category == null) {
                    ref.read(trackingNotifierProvider.notifier).addCategory(
                      AppCategory(name: name, type: type, icon: icon),
                    );
                  } else {
                    ref.read(trackingNotifierProvider.notifier).updateCategory(
                      AppCategory(id: category.id, name: name, type: type, icon: icon),
                    );
                  }
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Kelola Kategori', style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.colorVibrantBlue,
          labelColor: Colors.white,
          unselectedLabelColor: AppTheme.colorIceBlue,
          tabs: const [
            Tab(text: 'Pengeluaran'),
            Tab(text: 'Pemasukan'),
          ],
        ),
      ),
      body: categoriesAsync.when(
        data: (categories) {
          final expenses = categories.where((c) => c.type == 'expense').toList();
          final incomes = categories.where((c) => c.type == 'income').toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _buildCategoryList(expenses),
              _buildCategoryList(incomes),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildCategoryList(List<AppCategory> list) {
    if (list.isEmpty) {
      return const Center(child: Text('Belum ada kategori.', style: TextStyle(color: AppTheme.colorIceBlue)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (ctx, i) {
        final cat = list[i];
        final isIncome = cat.type == 'income';
        final color = isIncome ? AppTheme.accentGreen : AppTheme.accentRed;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(isIncome ? Icons.trending_up : Icons.trending_down, color: color),
            ),
            title: Text(cat.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: AppTheme.colorIceBlue, size: 20),
                  onPressed: () => _showAddEditDialog(cat),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppTheme.accentRed, size: 20),
                  onPressed: () async {
                    try {
                      await ref.read(trackingNotifierProvider.notifier).deleteCategory(cat.id!);
                      CustomToast.show(context, 'Kategori berhasil dihapus', isSuccess: true);
                    } catch (e) {
                      CustomToast.show(
                        context,
                        'Gagal menghapus! Kategori ini sedang digunakan oleh transaksi atau budget.',
                        isSuccess: false,
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
