import 'dart:async';
import 'dart:math';
import '../models/stock.dart';

class MarketDataService {
  final _random = Random();
  Timer? _timer;

  final List<Stock> _initialStocks = [
    Stock(symbol: 'RELIANCE', name: 'Reliance Industries', ltp: 2878.45, previousClose: 2853.80),
    Stock(symbol: 'TCS', name: 'Tata Consultancy Services', ltp: 3644.90, previousClose: 3626.60),
    Stock(symbol: 'INFY', name: 'Infosys Limited', ltp: 1642.75, previousClose: 1633.15),
    Stock(symbol: 'HDFCBANK', name: 'HDFC Bank Limited', ltp: 1635.20, previousClose: 1643.05),
    Stock(symbol: 'ICICIBANK', name: 'ICICI Bank Limited', ltp: 1213.80, previousClose: 1207.40),
    Stock(symbol: 'SBIN', name: 'State Bank of India', ltp: 812.35, previousClose: 815.45),
    Stock(symbol: 'ITC', name: 'ITC Limited', ltp: 456.70, previousClose: 453.45),
    Stock(symbol: 'LT', name: 'Larsen & Toubro', ltp: 3287.90, previousClose: 3272.30),
    Stock(symbol: 'BHARTIARTL', name: 'Bharti Airtel', ltp: 1598.15, previousClose: 1602.85),
    Stock(symbol: 'AXISBANK', name: 'Axis Bank', ltp: 1078.60, previousClose: 1073.25),
  ];

  late List<Stock> _currentStocks;
  final _stockStreamController = StreamController<List<Stock>>.broadcast();

  Stream<List<Stock>> get stockStream => _stockStreamController.stream;
  List<Stock> get currentStocks => _currentStocks;

  MarketDataService() {
    _currentStocks = List.from(_initialStocks);
    // initial emission
    Future.microtask(() => _stockStreamController.add(_currentStocks));
  }

  void startFeed({Duration tickRate = const Duration(milliseconds: 500)}) {
    _timer?.cancel();
    _timer = Timer.periodic(tickRate, (_) {
      _tick();
    });
  }

  void stopFeed() {
    _timer?.cancel();
  }

  void _tick() {
    // Update 1 to 5 stocks per tick
    int numUpdates = _random.nextInt(5) + 1;
    for (int i = 0; i < numUpdates; i++) {
      int indexToUpdate = _random.nextInt(_currentStocks.length);
      Stock stock = _currentStocks[indexToUpdate];
      
      double changePercent = (_random.nextDouble() - 0.5) * 0.5; // -0.25% to +0.25%
      double priceChange = stock.ltp * (changePercent / 100);
      double newLtp = double.parse((stock.ltp + priceChange).toStringAsFixed(2));

      _currentStocks[indexToUpdate] = stock.copyWith(ltp: newLtp);
    }
    _stockStreamController.add(List.from(_currentStocks));
  }
}
