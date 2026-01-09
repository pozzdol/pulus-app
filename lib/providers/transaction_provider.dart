import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../models/wallet_model.dart';

class TransactionProvider with ChangeNotifier {
  List<TransactionModel> _transactions = [];
  List<CategoryModel> _categories = [];

  List<TransactionModel> get transactions => _transactions;
  List<CategoryModel> get categories => _categories;

  List<WalletModel> _wallets = [];
  List<WalletModel> get wallets => _wallets;

  int? _homeWalletFilter;
  int? get homeWalletFilter => _homeWalletFilter;

  void setHomeWalletFilter(int? walletId) {
    _homeWalletFilter = walletId;
    notifyListeners();
  }

  double getWalletBalance(int walletId) {
    final wallet = _wallets.firstWhere(
      (w) => w.id == walletId,
      orElse: () => WalletModel(name: '?', initialBalance: 0),
    );
    double total = wallet.initialBalance.toDouble();

    for (var tx in _transactions) {
      if (tx.walletId == walletId) {
        final cat = _categories.firstWhere(
          (c) => c.id == tx.categoryId,
          orElse: () => CategoryModel(name: '?', type: 0),
        );

        if (cat.type == 1) {
          total += tx.amount;
        } else if (cat.type == 2) {
          total -= tx.amount;
        }
      }
    }
    return total;
  }

  List<TransactionModel> get filteredTransactions {
    if (_homeWalletFilter == null) {
      return _transactions;
    }
    return _transactions
        .where((tx) => tx.walletId == _homeWalletFilter)
        .toList();
  }

  Future<void> loadData() async {
    await _fetchCategories();
    await _fetchWallets();
    await _fetchTransactions();
  }

  Future<void> _fetchTransactions() async {
    final dataList = await DatabaseHelper().getTransactions();
    _transactions = dataList
        .map((item) => TransactionModel.fromMap(item))
        .toList();
    notifyListeners();
  }

  Future<void> _fetchCategories() async {
    final dataList = await DatabaseHelper().getCategories();
    _categories = dataList.map((item) => CategoryModel.fromMap(item)).toList();
    notifyListeners();
  }

  Future<void> _fetchWallets() async {
    final dataList = await DatabaseHelper().getWallets();
    _wallets = dataList.map((item) => WalletModel.fromMap(item)).toList();
    notifyListeners();
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    await DatabaseHelper().insertTransaction(transaction.toMap());
    await _fetchTransactions();
  }

  Future<void> addCategory(String name, int type) async {
    final newCategory = CategoryModel(name: name, type: type);
    await DatabaseHelper().insertCategory(newCategory.toMap());
    await _fetchCategories();
  }

  Future<void> addWallet(String name) async {
    final newWallet = WalletModel(name: name);
    await DatabaseHelper().insertWallet(newWallet.toMap());
    await _fetchWallets();
  }

  Future<void> deleteTransaction(int id) async {
    await DatabaseHelper().deleteTransaction(id);
    await _fetchTransactions();
  }

  Future<void> deleteCategory(int id) async {
    await DatabaseHelper().deleteCategory(id);
    await _fetchCategories();
  }

  Future<void> deleteWallet(int id) async {
    await DatabaseHelper().deleteWallet(id);
    await _fetchWallets();
  }

  int get totalPemasukan {
    return _transactions
        .where((tx) {
          final cat = _categories.firstWhere(
            (c) => c.id == tx.categoryId,
            orElse: () => CategoryModel(name: 'Unknown', type: 0),
          );
          return cat.type == 1;
        })
        .fold(0, (sum, item) => sum + item.amount);
  }

  int get totalPengeluaran {
    return _transactions
        .where((tx) {
          final cat = _categories.firstWhere(
            (c) => c.id == tx.categoryId,
            orElse: () => CategoryModel(name: 'Unknown', type: 0),
          );
          return cat.type == 2;
        })
        .fold(0, (sum, item) => sum + item.amount);
  }

  Map<String, double> getExpenseByCategory({int? walletId}) {
    Map<String, double> data = {};

    for (var tx in _transactions) {
      if (walletId != null && tx.walletId != walletId) {
        continue;
      }

      final cat = _categories.firstWhere(
        (c) => c.id == tx.categoryId,
        orElse: () => CategoryModel(name: 'Lainnya', type: 0),
      );

      if (cat.type == 2) {
        if (data.containsKey(cat.name)) {
          data[cat.name] = data[cat.name]! + tx.amount;
        } else {
          data[cat.name] = tx.amount.toDouble();
        }
      }
    }
    return data;
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    await DatabaseHelper().updateTransaction(transaction.toMap());
    await _fetchTransactions();
  }
}
