import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/custom_toast.dart';
import '../../tracking/providers/tracking_provider.dart';
import '../../../models/account.dart';

class ManageAccountsScreen extends ConsumerWidget {
  const ManageAccountsScreen({super.key});

  static const Map<String, IconData> accountIcons = {
    'wallet': Icons.account_balance_wallet_outlined,
    'card': Icons.credit_card_outlined,
    'digital': Icons.phone_android_outlined,
    'cash': Icons.payments_outlined,
    'savings': Icons.savings_outlined,
    'business': Icons.business_center_outlined,
    'investment': Icons.trending_up_outlined,
    'crypto': Icons.currency_bitcoin_outlined,
  };

  static const Map<String, String> accountIconLabels = {
    'wallet': 'Dompet',
    'card': 'Kartu Bank',
    'digital': 'E-Wallet',
    'cash': 'Tunai',
    'savings': 'Tabungan',
    'business': 'Bisnis',
    'investment': 'Investasi',
    'crypto': 'Kripto',
  };

  void _showAddEditDialog(BuildContext context, WidgetRef ref, [Account? account]) {
    final nameCtrl = TextEditingController(text: account?.name ?? '');
    final balanceCtrl = TextEditingController(text: account != null ? account.balance.toStringAsFixed(0) : '0');
    String selectedIcon = account?.icon ?? 'wallet';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.cardBg,
          title: Text(account == null ? 'Tambah Akun' : 'Edit Akun', style: const TextStyle(color: Colors.white)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Nama Akun',
                    labelStyle: TextStyle(color: AppTheme.colorIceBlue),
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.colorIceBlue)),
                    focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.colorVibrantBlue)),
                  ),
                ),
                if (account == null) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: balanceCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [ThousandsSeparatorInputFormatter()],
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Saldo Awal',
                      labelStyle: TextStyle(color: AppTheme.colorIceBlue),
                      prefixText: 'Rp ',
                      prefixStyle: TextStyle(color: Colors.white),
                      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.colorIceBlue)),
                      focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.colorVibrantBlue)),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                const Text('Pilih Icon Akun:', style: TextStyle(color: AppTheme.colorIceBlue, fontSize: 13)),
                const SizedBox(height: 10),
                // Horizontal Icon Selector Row
                GridView.count(
                  crossAxisCount: 4,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.0,
                  children: accountIcons.keys.map((iconKey) {
                    final isSelected = selectedIcon == iconKey;
                    return GestureDetector(
                      onTap: () {
                        setDialogState(() => selectedIcon = iconKey);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected ? AppTheme.colorVibrantBlue : Colors.white.withOpacity(0.04),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? AppTheme.colorIceBlue : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            accountIcons[iconKey],
                            color: isSelected ? Colors.white : AppTheme.colorIceBlue,
                            size: 24,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    accountIconLabels[selectedIcon] ?? '',
                    style: const TextStyle(color: AppTheme.colorIceBlue, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal', style: TextStyle(color: AppTheme.colorIceBlue)),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameCtrl.text.trim();
                final balance = double.tryParse(balanceCtrl.text.replaceAll('.', '')) ?? 0.0;
                if (name.isNotEmpty) {
                  if (account == null) {
                    ref.read(trackingNotifierProvider.notifier).addAccount(
                      Account(name: name, balance: balance, icon: selectedIcon),
                    );
                  } else {
                    ref.read(trackingNotifierProvider.notifier).updateAccount(
                      Account(id: account.id, name: name, balance: account.balance, icon: selectedIcon),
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
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountsProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Kelola Akun', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: accountsAsync.when(
        data: (accounts) {
          if (accounts.isEmpty) {
            return const Center(child: Text('Belum ada akun.', style: TextStyle(color: AppTheme.colorIceBlue)));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: accounts.length,
            itemBuilder: (ctx, i) {
              final acc = accounts[i];
              final IconData iconData = accountIcons[acc.icon] ?? Icons.account_balance_wallet_outlined;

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
                      color: AppTheme.colorVibrantBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(iconData, color: AppTheme.colorVibrantBlue),
                  ),
                  title: Text(acc.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                  subtitle: Text(
                    CurrencyFormatter.formatRupiah(acc.balance),
                    style: const TextStyle(color: AppTheme.colorIceBlue, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, color: AppTheme.colorIceBlue, size: 20),
                        onPressed: () => _showAddEditDialog(context, ref, acc),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppTheme.accentRed, size: 20),
                        onPressed: () async {
                          try {
                            await ref.read(trackingNotifierProvider.notifier).deleteAccount(acc.id!);
                            CustomToast.show(context, 'Akun berhasil dihapus', isSuccess: true);
                          } catch (e) {
                            CustomToast.show(
                              context,
                              'Gagal menghapus! Akun ini sedang digunakan oleh transaksi.',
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
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}
