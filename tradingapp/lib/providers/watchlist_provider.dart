import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/watchlist.dart';

final _initialWatchlists = [
  Watchlist(id: '1', name: 'My Watchlist', symbols: ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK', 'ICICIBANK', 'SBIN']),
  Watchlist(id: '2', name: 'Banking Stocks', symbols: ['HDFCBANK', 'ICICIBANK', 'SBIN', 'AXISBANK']),
  Watchlist(id: '3', name: 'IT Stocks', symbols: ['TCS', 'INFY']),
  Watchlist(id: '4', name: 'Favourites', symbols: ['RELIANCE', 'LT']),
];

class WatchlistNotifier extends StateNotifier<List<Watchlist>> {
  WatchlistNotifier() : super(_initialWatchlists) {
    _loadWatchlists();
  }

  Future<void> _loadWatchlists() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList('watchlists');
    if (jsonList != null && jsonList.isNotEmpty) {
      state = jsonList.map((jsonStr) => Watchlist.fromJson(jsonStr)).toList();
    }
  }

  Future<void> _saveWatchlists() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = state.map((w) => w.toJson()).toList();
    await prefs.setStringList('watchlists', jsonList);
  }

  void reorderStock(String watchlistId, int oldIndex, int newIndex) {
    final watchlistIndex = state.indexWhere((w) => w.id == watchlistId);
    if (watchlistIndex != -1) {
      final watchlist = state[watchlistIndex];
      final newSymbols = List<String>.from(watchlist.symbols);
      
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final symbol = newSymbols.removeAt(oldIndex);
      newSymbols.insert(newIndex, symbol);
      
      final updatedWatchlist = watchlist.copyWith(symbols: newSymbols);
      final newState = List<Watchlist>.from(state);
      newState[watchlistIndex] = updatedWatchlist;
      state = newState;
      _saveWatchlists();
    }
  }

  void removeStock(String watchlistId, String symbol) {
    final watchlistIndex = state.indexWhere((w) => w.id == watchlistId);
    if (watchlistIndex != -1) {
      final watchlist = state[watchlistIndex];
      final newSymbols = List<String>.from(watchlist.symbols)..remove(symbol);
      
      final updatedWatchlist = watchlist.copyWith(symbols: newSymbols);
      final newState = List<Watchlist>.from(state);
      newState[watchlistIndex] = updatedWatchlist;
      state = newState;
      _saveWatchlists();
    }
  }

  void addStock(String watchlistId, String symbol) {
    final watchlistIndex = state.indexWhere((w) => w.id == watchlistId);
    if (watchlistIndex != -1) {
      final watchlist = state[watchlistIndex];
      if (!watchlist.symbols.contains(symbol)) {
        final newSymbols = List<String>.from(watchlist.symbols)..add(symbol);
        final updatedWatchlist = watchlist.copyWith(symbols: newSymbols);
        final newState = List<Watchlist>.from(state);
        newState[watchlistIndex] = updatedWatchlist;
        state = newState;
        _saveWatchlists();
      }
    }
  }
}

final watchlistProvider = StateNotifierProvider<WatchlistNotifier, List<Watchlist>>((ref) {
  return WatchlistNotifier();
});

final selectedWatchlistIdProvider = StateProvider<String?>((ref) => '1');
