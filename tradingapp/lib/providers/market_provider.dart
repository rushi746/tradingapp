import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/stock.dart';
import '../services/market_data_service.dart';

final marketDataServiceProvider = Provider<MarketDataService>((ref) {
  final service = MarketDataService();
  service.startFeed();
  ref.onDispose(() => service.stopFeed());
  return service;
});

final marketStocksProvider = StreamProvider<List<Stock>>((ref) {
  final service = ref.watch(marketDataServiceProvider);
  return service.stockStream;
});
