import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/holding.dart';

// Wallet Provider
class WalletNotifier extends StateNotifier<double> {
  WalletNotifier() : super(125430.50) {
    _loadBalance();
  }

  Future<void> _loadBalance() async {
    final prefs = await SharedPreferences.getInstance();
    final balance = prefs.getDouble('wallet_balance');
    if (balance != null) {
      state = balance;
    }
  }

  Future<void> updateBalance(double newBalance) async {
    state = newBalance;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('wallet_balance', newBalance);
  }
}

final walletBalanceProvider = StateNotifierProvider<WalletNotifier, double>((ref) {
  return WalletNotifier();
});


// Mock Initial Holdings
final _initialHoldings = [
  Holding(symbol: 'RELIANCE', quantity: 10, averageCost: 2450.00),
  Holding(symbol: 'TCS', quantity: 5, averageCost: 3200.00),
  Holding(symbol: 'INFY', quantity: 15, averageCost: 1500.00),
  Holding(symbol: 'ICICIBANK', quantity: 20, averageCost: 950.00),
  Holding(symbol: 'LT', quantity: 8, averageCost: 2800.00),
  Holding(symbol: 'HDFCBANK', quantity: 10, averageCost: 1700.00),
  Holding(symbol: 'SBIN', quantity: 30, averageCost: 850.00),
  Holding(symbol: 'BHARTIARTL', quantity: 12, averageCost: 1650.00),
];

// Holdings Provider
class HoldingsNotifier extends StateNotifier<List<Holding>> {
  HoldingsNotifier() : super(_initialHoldings) {
    _loadHoldings();
  }

  Future<void> _loadHoldings() async {
    final prefs = await SharedPreferences.getInstance();
    final holdingsJson = prefs.getStringList('holdings');
    if (holdingsJson != null) {
      state = holdingsJson.map((jsonStr) => Holding.fromJson(jsonStr)).toList();
    }
  }

  Future<void> _saveHoldings() async {
    final prefs = await SharedPreferences.getInstance();
    final holdingsJson = state.map((h) => h.toJson()).toList();
    await prefs.setStringList('holdings', holdingsJson);
  }

  void addOrUpdateHolding(String symbol, int quantity, double price) {
    final index = state.indexWhere((h) => h.symbol == symbol);
    if (index >= 0) {
      final current = state[index];
      final totalQty = current.quantity + quantity;
      final totalCost = (current.quantity * current.averageCost) + (quantity * price);
      final newAvgCost = totalCost / totalQty;
      
      final updatedHolding = Holding(symbol: symbol, quantity: totalQty, averageCost: newAvgCost);
      final newState = List<Holding>.from(state);
      newState[index] = updatedHolding;
      state = newState;
    } else {
      final newHolding = Holding(symbol: symbol, quantity: quantity, averageCost: price);
      state = [...state, newHolding];
    }
    _saveHoldings();
  }

  void removeOrUpdateHolding(String symbol, int quantity) {
    final index = state.indexWhere((h) => h.symbol == symbol);
    if (index >= 0) {
      final current = state[index];
      final newQty = current.quantity - quantity;
      
      if (newQty <= 0) {
        // Remove holding entirely
        final newState = List<Holding>.from(state);
        newState.removeAt(index);
        state = newState;
      } else {
        // Update quantity, avg cost remains same
        final updatedHolding = Holding(symbol: symbol, quantity: newQty, averageCost: current.averageCost);
        final newState = List<Holding>.from(state);
        newState[index] = updatedHolding;
        state = newState;
      }
      _saveHoldings();
    }
  }
}

final holdingsProvider = StateNotifierProvider<HoldingsNotifier, List<Holding>>((ref) {
  return HoldingsNotifier();
});
