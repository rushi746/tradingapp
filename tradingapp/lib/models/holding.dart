import 'dart:convert';

class Holding {
  final String symbol;
  final int quantity;
  final double averageCost;

  Holding({
    required this.symbol,
    required this.quantity,
    required this.averageCost,
  });

  double get totalInvested => quantity * averageCost;

  Map<String, dynamic> toMap() {
    return {
      'symbol': symbol,
      'quantity': quantity,
      'averageCost': averageCost,
    };
  }

  factory Holding.fromMap(Map<String, dynamic> map) {
    return Holding(
      symbol: map['symbol'] ?? '',
      quantity: map['quantity']?.toInt() ?? 0,
      averageCost: map['averageCost']?.toDouble() ?? 0.0,
    );
  }

  String toJson() => json.encode(toMap());

  factory Holding.fromJson(String source) => Holding.fromMap(json.decode(source));
}
