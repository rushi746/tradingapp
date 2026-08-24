class Stock {
  final String symbol;
  final String name;
  final double ltp;
  final double previousClose;

  Stock({
    required this.symbol,
    required this.name,
    required this.ltp,
    required this.previousClose,
  });

  double get change => ltp - previousClose;
  double get changePercent => (change / previousClose) * 100;
  bool get isPositive => change >= 0;

  Stock copyWith({
    String? symbol,
    String? name,
    double? ltp,
    double? previousClose,
  }) {
    return Stock(
      symbol: symbol ?? this.symbol,
      name: name ?? this.name,
      ltp: ltp ?? this.ltp,
      previousClose: previousClose ?? this.previousClose,
    );
  }
}
