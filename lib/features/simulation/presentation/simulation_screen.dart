import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../providers/simulation_provider.dart';
import '../../ai/providers/ai_provider.dart';
import '../../ai/data/ai_repository.dart';

class SimulationScreen extends ConsumerStatefulWidget {
  const SimulationScreen({super.key});

  @override
  ConsumerState<SimulationScreen> createState() => _SimulationScreenState();
}

class _SimulationScreenState extends ConsumerState<SimulationScreen> {
  final _nameCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  String _planType = 'expense'; // 'expense' or 'income' for adding
  String _activeListTab = 'expense'; // 'expense' or 'income' for viewing list

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  void _addPlan() {
    final name = _nameCtrl.text.trim();
    final amount = double.tryParse(_amountCtrl.text.replaceAll('.', '')) ?? 0.0;
    if (name.isNotEmpty && amount > 0) {
      ref.read(simulationPlansProvider.notifier).addPlan(name, amount, _planType);
      _nameCtrl.clear();
      _amountCtrl.clear();
      // Auto switch viewing list to the type of plan just added
      setState(() => _activeListTab = _planType);
    }
  }

  void _showEditStartBalanceDialog(double currentBalance) {
    final ctrl = TextEditingController(text: currentBalance.toStringAsFixed(0));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        title: const Text('Set Saldo Awal Simulasi', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: ctrl,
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
        actions: [
          TextButton(
            onPressed: () {
              ref.read(initialSimulationBalanceProvider.notifier).reset();
              Navigator.pop(ctx);
            },
            child: const Text('Reset default', style: TextStyle(color: Colors.orange)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: AppTheme.colorIceBlue)),
          ),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(ctrl.text.replaceAll('.', '')) ?? 0.0;
              ref.read(initialSimulationBalanceProvider.notifier).setBalance(val);
              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final projectedBalance = ref.watch(projectedBalanceProvider);
    final plans = ref.watch(simulationPlansProvider);
    final startBalance = ref.watch(initialSimulationBalanceProvider);
    final isNeg = projectedBalance < 0;

    final filteredPlans = plans.where((p) => p.type == _activeListTab).toList();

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
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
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
                                'Simulasi What-If',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Data simulasi akan reset saat Anda keluar',
                                style: TextStyle(color: AppTheme.colorIceBlue, fontSize: 13),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(Icons.refresh, color: Colors.white),
                            onPressed: () {
                              ref.read(simulationPlansProvider.notifier).clear();
                              ref.read(initialSimulationBalanceProvider.notifier).reset();
                            },
                          )
                        ],
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withOpacity(0.15)),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'Saldo Proyeksi Akhir',
                              style: TextStyle(color: AppTheme.colorIceBlue, fontSize: 13),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              CurrencyFormatter.formatRupiah(projectedBalance),
                              style: TextStyle(
                                color: isNeg ? AppTheme.accentRed : AppTheme.accentGreen,
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Large touch target start balance editor row
                            GestureDetector(
                              onTap: () => _showEditStartBalanceDialog(startBalance),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.06),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: const [
                                        Icon(Icons.edit_outlined, color: AppTheme.colorIceBlue, size: 16),
                                        SizedBox(width: 8),
                                        Text(
                                          'Saldo Awal Proyeksi',
                                          style: TextStyle(color: AppTheme.colorIceBlue, fontSize: 12, fontWeight: FontWeight.w500),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      CurrencyFormatter.formatRupiah(startBalance),
                                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── Input Rencana Baru ──────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.06)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tambah Rencana Baru',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Adding Type Switcher Segment
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Pengeluaran (-)')),
                            selected: _planType == 'expense',
                            onSelected: (selected) {
                              if (selected) setState(() => _planType = 'expense');
                            },
                            selectedColor: AppTheme.accentRed.withOpacity(0.2),
                            labelStyle: TextStyle(
                              color: _planType == 'expense' ? AppTheme.accentRed : AppTheme.colorIceBlue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Pendapatan (+)')),
                            selected: _planType == 'income',
                            onSelected: (selected) {
                              if (selected) setState(() => _planType = 'income');
                            },
                            selectedColor: AppTheme.accentGreen.withOpacity(0.2),
                            labelStyle: TextStyle(
                              color: _planType == 'income' ? AppTheme.accentGreen : AppTheme.colorIceBlue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _nameCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Nama rencana',
                        labelStyle: const TextStyle(color: AppTheme.colorIceBlue, fontSize: 13),
                        filled: true,
                        fillColor: AppTheme.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: AppTheme.colorVibrantBlue, width: 1.5),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _amountCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [ThousandsSeparatorInputFormatter()],
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Jumlah',
                        labelStyle: const TextStyle(color: AppTheme.colorIceBlue, fontSize: 13),
                        prefixText: 'Rp ',
                        prefixStyle: const TextStyle(color: Colors.white),
                        filled: true,
                        fillColor: AppTheme.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: AppTheme.colorVibrantBlue, width: 1.5),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _addPlan,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Tambah Rencana', style: TextStyle(fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.colorVibrantBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Beautiful Tab Switcher (Unified List UX) ──────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _activeListTab = 'expense'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _activeListTab == 'expense' ? AppTheme.accentRed.withOpacity(0.12) : AppTheme.cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _activeListTab == 'expense' ? AppTheme.accentRed.withOpacity(0.5) : Colors.white.withOpacity(0.06),
                          ),
                        ),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.trending_down, color: _activeListTab == 'expense' ? AppTheme.accentRed : AppTheme.colorIceBlue, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                'Pengeluaran (${plans.where((p) => p.type == 'expense').length})',
                                style: TextStyle(
                                  color: _activeListTab == 'expense' ? Colors.white : AppTheme.colorIceBlue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _activeListTab = 'income'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _activeListTab == 'income' ? AppTheme.accentGreen.withOpacity(0.12) : AppTheme.cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _activeListTab == 'income' ? AppTheme.accentGreen.withOpacity(0.5) : Colors.white.withOpacity(0.06),
                          ),
                        ),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.trending_up, color: _activeListTab == 'income' ? AppTheme.accentGreen : AppTheme.colorIceBlue, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                'Pendapatan (${plans.where((p) => p.type == 'income').length})',
                                style: TextStyle(
                                  color: _activeListTab == 'income' ? Colors.white : AppTheme.colorIceBlue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Beautiful Planned Lists ──────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            sliver: filteredPlans.isEmpty
                ? SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      decoration: BoxDecoration(
                        color: AppTheme.cardBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withOpacity(0.06)),
                      ),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              _activeListTab == 'expense' ? Icons.money_off_outlined : Icons.trending_up,
                              size: 40,
                              color: AppTheme.colorIceBlue.withOpacity(0.5),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _activeListTab == 'expense'
                                  ? 'Belum ada rencana pengeluaran.'
                                  : 'Belum ada rencana pendapatan.',
                              style: const TextStyle(color: AppTheme.colorIceBlue, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) {
                        final plan = filteredPlans[i];
                        final isIncome = plan.type == 'income';
                        final color = isIncome ? AppTheme.accentGreen : AppTheme.accentRed;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: AppTheme.cardBg,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white.withOpacity(0.06)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  isIncome ? Icons.add_rounded : Icons.remove_rounded,
                                  color: color,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      plan.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${isIncome ? '+' : '-'}${CurrencyFormatter.formatRupiah(plan.amount)}',
                                      style: TextStyle(
                                          color: color,
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: AppTheme.colorIceBlue, size: 20),
                                onPressed: () => ref
                                    .read(simulationPlansProvider.notifier)
                                    .removePlan(plan.id),
                              ),
                            ],
                          ),
                        );
                      },
                      childCount: filteredPlans.length,
                    ),
                  ),
          ),

          if (plans.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _showAiAnalysisSheet(context, startBalance, plans, projectedBalance),
                    icon: const Icon(Icons.auto_awesome, size: 18),
                    label: const Text('Analisa Hasil AI', style: TextStyle(fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.colorVibrantBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                      shadowColor: AppTheme.colorVibrantBlue.withOpacity(0.3),
                    ),
                  ),
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 110)),
        ],
      ),
    );
  }

  void _showAiAnalysisSheet(
    BuildContext context,
    double initialBalance,
    List<SimulationPlan> plans,
    double projectedBalance,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _SimulationAiAnalysisSheet(
        initialBalance: initialBalance,
        plans: plans,
        projectedBalance: projectedBalance,
      ),
    );
  }
}

class _SimulationAiAnalysisSheet extends ConsumerStatefulWidget {
  final double initialBalance;
  final List<SimulationPlan> plans;
  final double projectedBalance;

  const _SimulationAiAnalysisSheet({
    required this.initialBalance,
    required this.plans,
    required this.projectedBalance,
  });

  @override
  ConsumerState<_SimulationAiAnalysisSheet> createState() => _SimulationAiAnalysisSheetState();
}

class _SimulationAiAnalysisSheetState extends ConsumerState<_SimulationAiAnalysisSheet> {
  bool _isLoading = true;
  bool _isSendingFollowUp = false;
  String? _error;
  final List<Map<String, String>> _messages = [];
  final _chatCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchAnalysis();
  }

  @override
  void dispose() {
    _chatCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchAnalysis() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _messages.clear();
    });

    try {
      final repo = ref.read(aiRepositoryProvider);
      final res = await repo.analyzeSimulation(
        initialBalance: widget.initialBalance,
        plans: widget.plans,
        projectedBalance: widget.projectedBalance,
      );
      setState(() {
        _messages.add({
          'role': 'assistant',
          'content': res,
        });
        _isLoading = false;
      });
      _scrollToBottom();
    } catch (e) {
      setState(() {
        _error = e.toString().replaceAll('Exception:', '').trim();
        _isLoading = false;
      });
    }
  }

  Future<void> _sendFollowUp() async {
    final text = _chatCtrl.text.trim();
    if (text.isEmpty || _isSendingFollowUp) return;

    _chatCtrl.clear();
    setState(() {
      _messages.add({
        'role': 'user',
        'content': text,
      });
      _isSendingFollowUp = true;
    });
    _scrollToBottom();

    try {
      final repo = ref.read(aiRepositoryProvider);
      final res = await repo.continueChat(_messages);
      setState(() {
        _messages.add({
          'role': 'assistant',
          'content': res,
        });
        _isSendingFollowUp = false;
      });
      _scrollToBottom();
    } catch (e) {
      setState(() {
        _messages.add({
          'role': 'assistant',
          'content': 'Gagal mengirim pesan: ${e.toString().replaceAll('Exception:', '').trim()}. Silakan coba lagi.',
        });
        _isSendingFollowUp = false;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Header Row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.colorVibrantBlue.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    color: AppTheme.colorVibrantBlue,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Analisa Hasil AI (Groq)',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Tanya jawab simulasi keuangan Anda',
                        style: TextStyle(
                          color: AppTheme.colorIceBlue,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppTheme.colorIceBlue),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(color: Colors.white10),
            const SizedBox(height: 16),

            // Content Area (Chat Messages or Loader)
            Flexible(
              child: _isLoading
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator(color: AppTheme.colorVibrantBlue),
                          const SizedBox(height: 20),
                          const Text(
                            'Groq sedang menganalisa...',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Memproyeksikan saldo awal Rp ${widget.initialBalance.toStringAsFixed(0)}...',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppTheme.colorIceBlue, fontSize: 12),
                          ),
                        ],
                      ),
                    )
                  : _error != null
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 32),
                          child: Column(
                            children: [
                              const Icon(Icons.error_outline, color: AppTheme.accentRed, size: 40),
                              const SizedBox(height: 16),
                              const Text(
                                'Gagal memuat analisis',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _error!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: AppTheme.colorIceBlue, fontSize: 12),
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton(
                                onPressed: _fetchAnalysis,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white.withOpacity(0.08),
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Coba Lagi'),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollCtrl,
                          shrinkWrap: true,
                          itemCount: _messages.length + (_isSendingFollowUp ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == _messages.length) {
                              return Align(
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 12, right: 48),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.06),
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(16),
                                      topRight: Radius.circular(16),
                                      bottomRight: Radius.circular(16),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: const [
                                      SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(strokeWidth: 1.5, color: AppTheme.colorIceBlue),
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'AI sedang mengetik...',
                                        style: TextStyle(color: AppTheme.colorIceBlue, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }

                            final msg = _messages[index];
                            final isUser = msg['role'] == 'user';

                            return Align(
                              alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                              child: Container(
                                margin: EdgeInsets.only(
                                  bottom: 12,
                                  left: isUser ? 48 : 0,
                                  right: isUser ? 0 : 48,
                                ),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: isUser 
                                      ? AppTheme.colorVibrantBlue 
                                      : Colors.white.withOpacity(0.06),
                                  borderRadius: BorderRadius.only(
                                    topLeft: const Radius.circular(16),
                                    topRight: const Radius.circular(16),
                                    bottomLeft: Radius.circular(isUser ? 16 : 0),
                                    bottomRight: Radius.circular(isUser ? 0 : 16),
                                  ),
                                ),
                                child: Text(
                                  msg['content'] ?? '',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13.5,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
            ),

            // Input Area
            if (!_isLoading && _error == null) ...[
              const SizedBox(height: 16),
              const Divider(color: Colors.white10, height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _chatCtrl,
                      style: const TextStyle(color: Colors.white, fontSize: 13.5),
                      decoration: InputDecoration(
                        hintText: 'Tanyakan lebih lanjut...',
                        hintStyle: const TextStyle(color: AppTheme.colorIceBlue, fontSize: 13.5),
                        filled: true,
                        fillColor: AppTheme.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                      onSubmitted: (_) => _sendFollowUp(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: AppTheme.colorVibrantBlue,
                    radius: 20,
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white, size: 16),
                      onPressed: _sendFollowUp,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
