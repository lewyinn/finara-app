import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/utils/custom_toast.dart';
import '../../../core/services/notification_service.dart';
import '../utils/backup_restore_helper.dart';
import '../providers/profile_provider.dart';
import '../../tracking/providers/tracking_provider.dart';
import 'manage_accounts_screen.dart';
import 'manage_categories_screen.dart';
import 'manage_transactions_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _backupHelper = BackupRestoreHelper();
  bool _isLoading = false;

  bool _notificationActive = false;
  int _reminderHour = 20;
  int _reminderMinute = 0;

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(sharedPreferencesProvider);
    _notificationActive = prefs.getBool('reminder_active') ?? false;
    _reminderHour = prefs.getInt('reminder_hour') ?? 20;
    _reminderMinute = prefs.getInt('reminder_minute') ?? 0;
  }

  Future<void> _handleBackup() async {
    setState(() => _isLoading = true);
    final success = await _backupHelper.backupData();
    setState(() => _isLoading = false);
    if (mounted) {
      CustomToast.show(
        context,
        success ? 'Backup berhasil!' : 'Backup gagal',
        isSuccess: success,
      );
    }
  }

  Future<void> _handleRestore() async {
    setState(() => _isLoading = true);
    final success = await _backupHelper.restoreData();
    setState(() => _isLoading = false);
    if (mounted) {
      if (success) {
        ref.invalidate(transactionsProvider);
        ref.invalidate(accountsProvider);
        ref.invalidate(categoriesProvider);
      }
      CustomToast.show(
        context,
        success ? 'Restore berhasil!' : 'Restore gagal atau dibatalkan',
        isSuccess: success,
      );
    }
  }

  Future<void> _handleLogout() async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        title: const Text('Mulai Ulang Finara?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Tindakan ini akan menghapus seluruh data keuangan Anda (transaksi, budget, kategori, akun) dan nama Anda dari perangkat ini. Data tidak dapat dipulihkan kembali.',
          style: TextStyle(color: AppTheme.colorIceBlue, fontSize: 13, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: AppTheme.colorIceBlue)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentRed),
            onPressed: () async {
              Navigator.pop(ctx);
              setState(() => _isLoading = true);
              try {
                // Clear Database
                await DatabaseHelper.instance.clearDatabase();
                // Clear SharedPreferences username
                await ref.read(usernameProvider.notifier).clearUsername();
                
                // Invalidate providers to refresh to default empty state
                ref.invalidate(transactionsProvider);
                ref.invalidate(accountsProvider);
                ref.invalidate(categoriesProvider);
              } catch (e) {
                if (mounted) {
                  CustomToast.show(context, 'Gagal meriset data: $e', isSuccess: false);
                }
              } finally {
                if (mounted) setState(() => _isLoading = false);
              }
            },
            child: const Text('Hapus & Mulai Ulang', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          CustomToast.show(context, 'Tidak dapat membuka link: $urlString', isSuccess: false);
        }
      }
    } catch (e) {
      if (mounted) {
        CustomToast.show(context, 'Error saat membuka link: $e', isSuccess: false);
      }
    }
  }

  void _showLicenseDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.cardBg,
          title: const Text(
            'Lisensi MIT (Finara)',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
          ),
          content: const SingleChildScrollView(
            child: Text(
              'MIT License\n\n'
              'Copyright (c) 2026 lewyinn\n\n'
              'Permission is hereby granted, free of charge, to any person obtaining a copy '
              'of this software and associated documentation files (the "Software"), to deal '
              'in the Software without restriction, including without limitation the rights '
              'to use, copy, modify, merge, publish, distribute, sublicense, and/or sell '
              'copies of the Software, and to permit persons to whom the Software is '
              'furnished to do so, subject to the following conditions:\n\n'
              'The above copyright notice and this permission notice shall be included in all '
              'copies or substantial portions of the Software.\n\n'
              'THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR '
              'IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, '
              'FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE '
              'AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER '
              'LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, '
              'OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE '
              'SOFTWARE.',
              style: TextStyle(color: AppTheme.colorIceBlue, fontSize: 12, height: 1.5),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup', style: TextStyle(color: AppTheme.colorVibrantBlue)),
            ),
          ],
        );
      },
    );
  }

  void _showEditNameDialog(String currentName) {
    final ctrl = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        title: const Text('Ubah Nama Panggilan', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: ctrl,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            labelText: 'Nama Panggilan',
            labelStyle: TextStyle(color: AppTheme.colorIceBlue),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.colorIceBlue)),
            focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.colorVibrantBlue)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: AppTheme.colorIceBlue)),
          ),
          ElevatedButton(
            onPressed: () {
              final newName = ctrl.text.trim();
              if (newName.isNotEmpty) {
                ref.read(usernameProvider.notifier).setUsername(newName);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _updateNotificationSettings(bool active, int hour, int minute) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool('reminder_active', active);
    await prefs.setInt('reminder_hour', hour);
    await prefs.setInt('reminder_minute', minute);

    setState(() {
      _notificationActive = active;
      _reminderHour = hour;
      _reminderMinute = minute;
    });

    if (active) {
      final granted = await NotificationService().requestPermissions();
      if (granted) {
        await NotificationService().scheduleDailyReminder(hour, minute);
      } else {
        await prefs.setBool('reminder_active', false);
        setState(() {
          _notificationActive = false;
        });
        if (mounted) {
          CustomToast.show(context, 'Izin notifikasi ditolak oleh sistem.', isSuccess: false);
        }
      }
    } else {
      await NotificationService().cancelDailyReminder();
    }
  }

  @override
  Widget build(BuildContext context) {
    final username = ref.watch(usernameProvider) ?? 'User';

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.colorDeepBlue, AppTheme.colorIndigo],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Pengaturan',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Kelola data dan preferensi aplikasi',
                        style: TextStyle(color: AppTheme.colorIceBlue, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _SectionTitle('Profil Pengguna'),
                const SizedBox(height: 10),
                _SettingsTile(
                  icon: Icons.person_outline,
                  iconColor: AppTheme.colorVibrantBlue,
                  title: 'Nama Panggilan',
                  subtitle: username,
                  onTap: () => _showEditNameDialog(username),
                ),
                const SizedBox(height: 24),
                _SectionTitle('Preferensi'),
                const SizedBox(height: 10),
                _NotificationSettingsTile(
                  isActive: _notificationActive,
                  hour: _reminderHour,
                  minute: _reminderMinute,
                  onToggle: (val) => _updateNotificationSettings(val, _reminderHour, _reminderMinute),
                  onTapTime: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(hour: _reminderHour, minute: _reminderMinute),
                      builder: (ctx, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.dark(
                              primary: AppTheme.colorVibrantBlue,
                              onPrimary: Colors.white,
                              surface: AppTheme.cardBg,
                              onSurface: Colors.white,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (time != null) {
                      _updateNotificationSettings(_notificationActive, time.hour, time.minute);
                    }
                  },
                ),
                const SizedBox(height: 24),
                _SectionTitle('Data & Backup'),
                const SizedBox(height: 10),
                _SettingsTile(
                  icon: Icons.backup_outlined,
                  iconColor: AppTheme.colorIceBlue,
                  title: 'Backup Data',
                  subtitle: 'Ekspor database ke penyimpanan lokal',
                  onTap: _handleBackup,
                  isLoading: _isLoading,
                ),
                const SizedBox(height: 10),
                _SettingsTile(
                  icon: Icons.restore_outlined,
                  iconColor: Colors.orange,
                  title: 'Restore Data',
                  subtitle: 'Impor database dari penyimpanan',
                  onTap: _handleRestore,
                  isLoading: _isLoading,
                ),
                const SizedBox(height: 24),
                _SectionTitle('Manajemen'),
                const SizedBox(height: 10),
                _SettingsTile(
                  icon: Icons.category_outlined,
                  iconColor: Colors.purple,
                  title: 'Kelola Kategori',
                  subtitle: 'Tambah, edit, atau hapus kategori',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ManageCategoriesScreen()),
                    );
                  },
                ),
                const SizedBox(height: 10),
                 _SettingsTile(
                  icon: Icons.account_balance_wallet_outlined,
                  iconColor: Colors.blue,
                  title: 'Kelola Akun',
                  subtitle: 'Tambah atau edit akun keuangan',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ManageAccountsScreen()),
                    );
                  },
                ),
                const SizedBox(height: 10),
                _SettingsTile(
                  icon: Icons.receipt_long_outlined,
                  iconColor: Colors.teal,
                  title: 'Riwayat Transaksi',
                  subtitle: 'Edit atau hapus transaksi keuangan',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ManageTransactionsScreen()),
                    );
                  },
                ),
                const SizedBox(height: 24),
                _SectionTitle('Aplikasi'),
                const SizedBox(height: 10),
                _SettingsTile(
                  icon: Icons.logout_outlined,
                  iconColor: AppTheme.accentRed,
                  title: 'Hapus Data & Mulai Ulang',
                  subtitle: 'Reset ulang nama dan bersihkan database',
                  onTap: _handleLogout,
                  isLoading: _isLoading,
                ),
                 _SectionTitle('Tentang & Lisensi'),
                 const SizedBox(height: 10),
                 const _SettingsTile(
                   icon: Icons.info_outline,
                   iconColor: Colors.grey,
                   title: 'Finara',
                   subtitle: 'Versi 1.0.0 (Fix) · Personal Finance Tracker',
                 ),
                 const SizedBox(height: 10),
                 _SettingsTile(
                   icon: Icons.gavel_outlined,
                   iconColor: Colors.cyan,
                   title: 'Lisensi Aplikasi',
                   subtitle: 'Lihat Ketentuan Lisensi MIT',
                   onTap: _showLicenseDialog,
                 ),
                 const SizedBox(height: 24),
                 _SectionTitle('Informasi Pengembang'),
                 const SizedBox(height: 10),
                 _SettingsTile(
                   icon: Icons.code_outlined,
                   iconColor: Colors.tealAccent,
                   title: 'GitHub (lewyinn)',
                   subtitle: 'https://github.com/lewyinn',
                   onTap: () => _launchURL('https://github.com/lewyinn'),
                 ),
                 const SizedBox(height: 10),
                 _SettingsTile(
                   icon: Icons.camera_alt_outlined,
                   iconColor: Colors.pinkAccent,
                   title: 'Instagram (ridhokurnwnn)',
                   subtitle: 'https://instagram.com/ridhokurnwnn',
                   onTap: () => _launchURL('https://instagram.com/ridhokurnwnn'),
                 ),
                 const SizedBox(height: 32),
                 const Center(
                   child: Text(
                     '© 2026 lewyinn. Hak Cipta Dilindungi.',
                     style: TextStyle(
                       color: Colors.white24,
                       fontSize: 11,
                       fontWeight: FontWeight.w500,
                     ),
                   ),
                 ),
                 const SizedBox(height: 110), // Prevent coverage by the floating nav bar
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppTheme.colorIceBlue,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title, subtitle;
  final VoidCallback? onTap;
  final String? badge;
  final bool isLoading;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.badge,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(color: AppTheme.colorIceBlue, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (isLoading && onTap != null)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  badge!,
                  style: const TextStyle(
                    color: AppTheme.colorIceBlue,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )
            else if (onTap != null)
              const Icon(Icons.chevron_right, color: AppTheme.colorIceBlue, size: 20),
          ],
        ),
      ),
    );
  }
}

class _NotificationSettingsTile extends StatelessWidget {
  final bool isActive;
  final int hour;
  final int minute;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTapTime;

  const _NotificationSettingsTile({
    required this.isActive,
    required this.hour,
    required this.minute,
    required this.onToggle,
    required this.onTapTime,
  });

  @override
  Widget build(BuildContext context) {
    final timeStr = '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.notifications_active_outlined, color: Colors.orange, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Pengingat Harian',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Pengingat harian untuk mencatat keuangan',
                      style: TextStyle(color: AppTheme.colorIceBlue, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Switch(
                value: isActive,
                activeColor: AppTheme.colorVibrantBlue,
                activeTrackColor: AppTheme.colorVibrantBlue.withOpacity(0.2),
                inactiveThumbColor: Colors.grey,
                inactiveTrackColor: Colors.white.withOpacity(0.06),
                onChanged: onToggle,
              ),
            ],
          ),
          if (isActive) ...[
            const SizedBox(height: 12),
            const Divider(color: Colors.white10, height: 1),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: onTapTime,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.access_time, color: AppTheme.colorIceBlue, size: 18),
                      SizedBox(width: 10),
                      Text(
                        'Waktu Pengingat',
                        style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.colorVibrantBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.colorVibrantBlue.withOpacity(0.2)),
                    ),
                    child: Text(
                      timeStr,
                      style: const TextStyle(
                        color: AppTheme.colorVibrantBlue,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
