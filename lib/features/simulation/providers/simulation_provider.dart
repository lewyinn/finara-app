import 'package:flutter_riverpod/flutter_riverpod.dart';

class SimulationPlan {
  final String id;
  final String name;
  final double amount;
  final String type; // 'income' or 'expense'

  SimulationPlan({
    required this.id,
    required this.name,
    required this.amount,
    required this.type,
  });
}

class InitialSimulationBalanceNotifier extends Notifier<double> {
  @override
  double build() => 0.0; // Default starting balance is 0.0 (independent simulation)

  void setBalance(double value) {
    state = value;
  }

  void reset() {
    state = 0.0;
  }
}

final initialSimulationBalanceProvider = NotifierProvider<InitialSimulationBalanceNotifier, double>(() {
  return InitialSimulationBalanceNotifier();
});

class SimulationNotifier extends Notifier<List<SimulationPlan>> {
  @override
  List<SimulationPlan> build() => [];

  void addPlan(String name, double amount, String type) {
    state = [
      ...state,
      SimulationPlan(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        amount: amount,
        type: type,
      )
    ];
  }

  void removePlan(String id) {
    state = state.where((p) => p.id != id).toList();
  }

  void clear() {
    state = [];
  }
}

final simulationPlansProvider = NotifierProvider<SimulationNotifier, List<SimulationPlan>>(() {
  return SimulationNotifier();
});

final projectedBalanceProvider = Provider<double>((ref) {
  final startBalance = ref.watch(initialSimulationBalanceProvider);
  final plans = ref.watch(simulationPlansProvider);

  double balance = startBalance;
  for (var plan in plans) {
    if (plan.type == 'income') {
      balance += plan.amount;
    } else {
      balance -= plan.amount;
    }
  }

  return balance;
});
