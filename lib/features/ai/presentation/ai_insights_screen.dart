import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../providers/ai_provider.dart';

class AiInsightsScreen extends ConsumerStatefulWidget {
  const AiInsightsScreen({super.key});

  @override
  ConsumerState<AiInsightsScreen> createState() => _AiInsightsScreenState();
}

class _AiInsightsScreenState extends ConsumerState<AiInsightsScreen> {
  late DateTime _selectedDate;
  bool _showInsight = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  // Safe manual month formatter to avoid LocaleDataException
  String _formatMonthYear(DateTime date) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final monthLabel = _formatMonthYear(_selectedDate);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          // ── Gradient Header Card ────────────────────────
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
                     children: [
                       Row(
                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                         children: [
                           const Column(
                             crossAxisAlignment: CrossAxisAlignment.start,
                             children: [
                               Text(
                                 'Insight AI',
                                 style: TextStyle(
                                   color: Colors.white,
                                   fontSize: 24,
                                   fontWeight: FontWeight.bold,
                                 ),
                               ),
                               Text(
                                 'Analisis keuangan bulanan',
                                 style: TextStyle(color: AppTheme.colorIceBlue, fontSize: 13),
                               ),
                             ],
                           ),
                           if (_showInsight)
                             GestureDetector(
                               onTap: () {
                                 ref.invalidate(monthlyInsightProvider(_selectedDate));
                               },
                               child: Container(
                                 padding: const EdgeInsets.all(10),
                                 decoration: BoxDecoration(
                                   color: Colors.white.withOpacity(0.12),
                                   borderRadius: BorderRadius.circular(12),
                                 ),
                                 child: const Icon(Icons.refresh, color: Colors.white, size: 20),
                               ),
                             ),
                         ],
                       ),
                       const SizedBox(height: 20),
                       // Month picker button
                       GestureDetector(
                         onTap: () async {
                           final picked = await _showMonthYearPicker(context, _selectedDate);
                           if (picked != null) {
                             setState(() {
                               _selectedDate = DateTime(picked.year, picked.month);
                               _showInsight = false; // Reset to hide insight when month changes
                             });
                           }
                         },
                         child: Container(
                           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                           decoration: BoxDecoration(
                             color: Colors.white.withOpacity(0.12),
                             borderRadius: BorderRadius.circular(12),
                             border: Border.all(color: Colors.white.withOpacity(0.15)),
                           ),
                           child: Row(
                             mainAxisSize: MainAxisSize.min,
                             children: [
                               const Icon(Icons.calendar_month, color: Colors.white, size: 16),
                               const SizedBox(width: 8),
                               Text(
                                 monthLabel,
                                 style: const TextStyle(
                                   color: Colors.white,
                                   fontWeight: FontWeight.w500,
                                 ),
                               ),
                               const SizedBox(width: 6),
                               const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 16),
                             ],
                           ),
                         ),
                       ),
                     ],
                  ),
                ),
              ),
            ),
          ),

          // ── Insight Content ──────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.all(24),
            sliver: SliverToBoxAdapter(
              child: _showInsight
                  ? ref.watch(monthlyInsightProvider(_selectedDate)).when(
                        data: (insight) => _InsightCard(insight: insight),
                        loading: () => const _LoadingCard(),
                        error: (e, _) => _ErrorCard(error: e.toString()),
                      )
                  : _buildRequestInsightPrompt(),
            ),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: 110), // Prevent coverage by the floating nav bar
          ),
        ],
      ),
    );
  }

  Widget _buildRequestInsightPrompt() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.colorVibrantBlue.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_awesome_outlined,
              color: AppTheme.colorVibrantBlue,
              size: 40,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Analisis Keuangan Pintar',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 8),
          const Text(
            'Dapatkan analisis mendalam pengeluaran dan saran finansial dari Gemini AI berdasarkan data transaksi Anda bulan ini.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.colorIceBlue, fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _showInsight = true;
                });
              },
              icon: const Icon(Icons.bolt, size: 18),
              label: const Text('Mulai Analisis Sekarang', style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.colorVibrantBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<DateTime?> _showMonthYearPicker(BuildContext context, DateTime initialDate) async {
    int selectedYear = initialDate.year;
    int selectedMonth = initialDate.month;

    return showDialog<DateTime>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.cardBg,
          title: const Text('Pilih Bulan & Tahun', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: AppTheme.colorIceBlue, size: 16),
                    onPressed: () {
                      setDialogState(() => selectedYear--);
                    },
                  ),
                  Text(
                    '$selectedYear',
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios, color: AppTheme.colorIceBlue, size: 16),
                    onPressed: selectedYear >= DateTime.now().year
                        ? null
                        : () {
                            setDialogState(() => selectedYear++);
                          },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 300,
                height: 200,
                child: GridView.builder(
                  shrinkWrap: true,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 1.5,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: 12,
                  itemBuilder: (context, index) {
                    final monthIndex = index + 1;
                    const monthsShort = [
                      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
                      'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'
                    ];
                    final isSelected = selectedMonth == monthIndex;
                    final isFuture = selectedYear == DateTime.now().year && monthIndex > DateTime.now().month;

                    return GestureDetector(
                      onTap: isFuture
                          ? null
                          : () {
                              setDialogState(() => selectedMonth = monthIndex);
                            },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.colorVibrantBlue
                              : (isFuture ? Colors.transparent : Colors.white.withOpacity(0.05)),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.colorVibrantBlue
                                : Colors.white.withOpacity(0.08),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            monthsShort[index],
                            style: TextStyle(
                              color: isFuture
                                  ? Colors.white24
                                  : (isSelected ? Colors.white : AppTheme.colorIceBlue),
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal', style: TextStyle(color: AppTheme.colorIceBlue)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx, DateTime(selectedYear, selectedMonth));
              },
              child: const Text('Pilih'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  final String insight;
  const _InsightCard({required this.insight});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.colorDeepBlue, AppTheme.colorIndigo],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Analisis Gemini AI',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Hasil analisis keuangan Anda',
                    style: TextStyle(color: AppTheme.colorIceBlue, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(color: Colors.white10),
          const SizedBox(height: 16),
          Text(
            insight,
            style: const TextStyle(
              fontSize: 14,
              height: 1.7,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(48),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: const Column(
        children: [
          CircularProgressIndicator(color: AppTheme.colorVibrantBlue),
          SizedBox(height: 20),
          Text(
            'Gemini sedang menganalisis\nkeuangan Anda...',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.colorIceBlue, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String error;
  const _ErrorCard({required this.error});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.accentRed),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: AppTheme.accentRed, size: 48),
          const SizedBox(height: 16),
          const Text(
            'Gagal memuat insight',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 8),
          const Text(
            'Pastikan kunci API Gemini sudah diisi di file .env',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.colorIceBlue, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
