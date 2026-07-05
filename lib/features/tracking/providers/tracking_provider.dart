import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/transaction.dart';
import '../../../models/category.dart';
import '../../../models/account.dart';
import '../data/tracking_repository.dart';

final trackingRepositoryProvider = Provider((ref) => TrackingRepository());

final transactionsProvider = FutureProvider<List<TransactionModel>>((ref) async {
  return ref.watch(trackingRepositoryProvider).getTransactions();
});

final categoriesProvider = FutureProvider<List<AppCategory>>((ref) async {
  return ref.watch(trackingRepositoryProvider).getCategories();
});

final accountsProvider = FutureProvider<List<Account>>((ref) async {
  return ref.watch(trackingRepositoryProvider).getAccounts();
});

final totalBalanceProvider = FutureProvider<double>((ref) async {
  final accounts = await ref.watch(accountsProvider.future);
  return accounts.fold<double>(0.0, (sum, acc) => sum + acc.balance);
});

class TrackingNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {
    // Initial state
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    state = const AsyncLoading();
    try {
      final repository = ref.read(trackingRepositoryProvider);
      await repository.addTransaction(transaction);
      _refreshData();
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    state = const AsyncLoading();
    try {
      final repository = ref.read(trackingRepositoryProvider);
      await repository.updateTransaction(transaction);
      _refreshData();
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> deleteTransaction(int id) async {
    state = const AsyncLoading();
    try {
      final repository = ref.read(trackingRepositoryProvider);
      await repository.deleteTransaction(id);
      _refreshData();
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  // Account management
  Future<void> addAccount(Account account) async {
    state = const AsyncLoading();
    try {
      final repository = ref.read(trackingRepositoryProvider);
      await repository.addAccount(account);
      ref.invalidate(accountsProvider);
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> updateAccount(Account account) async {
    state = const AsyncLoading();
    try {
      final repository = ref.read(trackingRepositoryProvider);
      await repository.updateAccount(account);
      ref.invalidate(accountsProvider);
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> deleteAccount(int id) async {
    state = const AsyncLoading();
    try {
      final repository = ref.read(trackingRepositoryProvider);
      await repository.deleteAccount(id);
      ref.invalidate(accountsProvider);
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  // Category management
  Future<void> addCategory(AppCategory category) async {
    state = const AsyncLoading();
    try {
      final repository = ref.read(trackingRepositoryProvider);
      await repository.addCategory(category);
      ref.invalidate(categoriesProvider);
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> updateCategory(AppCategory category) async {
    state = const AsyncLoading();
    try {
      final repository = ref.read(trackingRepositoryProvider);
      await repository.updateCategory(category);
      ref.invalidate(categoriesProvider);
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> deleteCategory(int id) async {
    state = const AsyncLoading();
    try {
      final repository = ref.read(trackingRepositoryProvider);
      await repository.deleteCategory(id);
      ref.invalidate(categoriesProvider);
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
  
  void _refreshData() {
    ref.invalidate(transactionsProvider);
    ref.invalidate(accountsProvider);
  }
}

final trackingNotifierProvider = AsyncNotifierProvider<TrackingNotifier, void>(() {
  return TrackingNotifier();
});
