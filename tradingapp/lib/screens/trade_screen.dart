import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/market_provider.dart';
import '../providers/portfolio_provider.dart';
import '../models/stock.dart';
import '../theme/app_theme.dart';
import 'order_success_screen.dart';

class TradeScreen extends ConsumerStatefulWidget {
  final String initialSymbol;
  const TradeScreen({super.key, this.initialSymbol = 'RELIANCE'});

  @override
  ConsumerState<TradeScreen> createState() => _TradeScreenState();
}

class _TradeScreenState extends ConsumerState<TradeScreen> {
  bool isBuy = true;
  final TextEditingController _qtyController = TextEditingController();
  final NumberFormat _currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹ ');

  double _lastLtp = 0;
  Color _flashColor = Colors.transparent;

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  void _onQtyChanged(String val) {
    setState(() {}); // Rebuild to update Order Value
  }

  @override
  Widget build(BuildContext context) {
    final balance = ref.watch(walletBalanceProvider);
    final stocksAsyncValue = ref.watch(marketStocksProvider);

    return Scaffold(
      appBar: AppBar(
        leading: Navigator.canPop(context) 
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: const Text('Buy / Sell', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.account_balance_wallet_outlined, color: AppTheme.success, size: 16),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Available Balance', style: TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                    Text(_currencyFormat.format(balance), style: const TextStyle(fontSize: 12, color: AppTheme.success, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      body: stocksAsyncValue.when(
        data: (stocks) {
          final stock = stocks.firstWhere((s) => s.symbol == widget.initialSymbol, orElse: () => stocks.first);
          
          if (_lastLtp != 0 && _lastLtp != stock.ltp) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  _flashColor = stock.ltp > _lastLtp 
                      ? AppTheme.success.withOpacity(0.3)
                      : AppTheme.error.withOpacity(0.3);
                });
                Future.delayed(const Duration(milliseconds: 300), () {
                  if (mounted) {
                    setState(() {
                      _flashColor = Colors.transparent;
                    });
                  }
                });
              }
            });
          }
          _lastLtp = stock.ltp;

          int qty = int.tryParse(_qtyController.text) ?? 0;
          double orderValue = qty * stock.ltp;
          double charges = 0.00; // Mock charges
          double totalPayable = orderValue + charges;

          bool isQtyEmptyOrZero = _qtyController.text.isEmpty || qty <= 0;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stock Info Card
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _flashColor == Colors.transparent ? AppTheme.surface : _flashColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.textSecondary.withOpacity(0.1)),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppTheme.surface,
                        radius: 24,
                        child: ClipOval(
                          child: Image.asset(
                            'assets/${stock.symbol.toLowerCase()}.png',
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Text(stock.symbol[0], style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 20)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(stock.symbol, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                            Text(stock.name, style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: Colors.blue.withOpacity(0.2), borderRadius: BorderRadius.circular(4)),
                                  child: const Text('NSE', style: TextStyle(color: Colors.blue, fontSize: 10, fontWeight: FontWeight.bold)),
                                ),
                                const SizedBox(width: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: AppTheme.success.withOpacity(0.2), borderRadius: BorderRadius.circular(4)),
                                  child: const Text('EQ', style: TextStyle(color: AppTheme.success, fontSize: 10, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Text(_currencyFormat.format(stock.ltp), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.success)),
                              const SizedBox(width: 4),
                              const Icon(Icons.arrow_upward, color: AppTheme.success, size: 16),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${stock.isPositive ? '+' : ''}${stock.change.toStringAsFixed(2)} ( ${stock.isPositive ? '+' : ''}${stock.changePercent.toStringAsFixed(2)}% )',
                            style: const TextStyle(color: AppTheme.success, fontSize: 12),
                          ),
                          const SizedBox(height: 8),
                          // Placeholder for sparkline
                          SizedBox(
                            width: 60,
                            height: 20,
                            child: CustomPaint(painter: MockSparklinePainter(color: AppTheme.success)),
                          )
                        ],
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                const Text('Side', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => isBuy = true),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isBuy ? AppTheme.success.withOpacity(0.1) : AppTheme.surface,
                            border: Border.all(color: isBuy ? AppTheme.success : AppTheme.surface),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: Text('BUY', style: TextStyle(color: isBuy ? AppTheme.success : AppTheme.textSecondary, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => isBuy = false),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: !isBuy ? AppTheme.error.withOpacity(0.1) : AppTheme.surface,
                            border: Border.all(color: !isBuy ? AppTheme.error : AppTheme.surface),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: Text('SELL', style: TextStyle(color: !isBuy ? AppTheme.error : AppTheme.textSecondary, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),
                const Text('Quantity', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _qtyController,
                          keyboardType: TextInputType.number,
                          onChanged: _onQtyChanged,
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Enter quantity',
                            hintStyle: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          if (qty > 0) {
                            _qtyController.text = (qty - 1).toString();
                            _onQtyChanged(_qtyController.text);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: AppTheme.background, borderRadius: BorderRadius.circular(4)),
                          child: const Icon(Icons.remove, size: 16),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () {
                          _qtyController.text = (qty + 1).toString();
                          _onQtyChanged(_qtyController.text);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: AppTheme.background, borderRadius: BorderRadius.circular(4)),
                          child: const Icon(Icons.add, size: 16),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Lot size: 1', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                    Text('Available to buy (margin): ${(balance / stock.ltp).floor()}', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  ],
                ),

                const SizedBox(height: 24),
                // Summary Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      _buildSummaryRow('Live Price (LTP)', _currencyFormat.format(stock.ltp), isLive: true),
                      const SizedBox(height: 12),
                      _buildSummaryRow('Order Value', _currencyFormat.format(orderValue)),
                      const SizedBox(height: 12),
                      _buildSummaryRow('Charges (Est.) ⓘ', _currencyFormat.format(charges)),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.0),
                        child: Divider(color: AppTheme.textSecondary, height: 1),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total Payable', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text(_currencyFormat.format(totalPayable), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    border: Border.all(color: Colors.blue.withOpacity(0.5)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info, color: Colors.blue, size: 18),
                      const SizedBox(width: 8),
                      const Expanded(child: Text('This order will be executed at market price.', style: TextStyle(fontSize: 12))),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isQtyEmptyOrZero ? null : () {
                      final walletNotifier = ref.read(walletBalanceProvider.notifier);
                      final holdingsNotifier = ref.read(holdingsProvider.notifier);
                      final holdings = ref.read(holdingsProvider);
                      
                      if (isBuy) {
                        if (balance < totalPayable) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                            content: Text('Insufficient balance for this order.'),
                            backgroundColor: AppTheme.error,
                          ));
                          return;
                        }
                        walletNotifier.updateBalance(balance - totalPayable);
                        holdingsNotifier.addOrUpdateHolding(stock.symbol, qty, stock.ltp);
                      } else {
                        final holding = holdings.where((h) => h.symbol == stock.symbol).firstOrNull;
                        if (holding == null || holding.quantity < qty) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                            content: Text('Insufficient quantity held for this order.'),
                            backgroundColor: AppTheme.error,
                          ));
                          return;
                        }
                        walletNotifier.updateBalance(balance + (qty * stock.ltp)); // ignoring charges on sell for simplicity
                        holdingsNotifier.removeOrUpdateHolding(stock.symbol, qty);
                      }

                      final newBalance = ref.read(walletBalanceProvider);
                      final updatedHoldings = ref.read(holdingsProvider);
                      final newHoldingQty = updatedHoldings.where((h) => h.symbol == stock.symbol).firstOrNull?.quantity ?? 0;

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => OrderSuccessScreen(
                            symbol: stock.symbol,
                            isBuy: isBuy,
                            quantity: qty,
                            executionPrice: stock.ltp,
                            previousBalance: balance,
                            newBalance: newBalance,
                            totalHoldings: newHoldingQty,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isBuy ? AppTheme.success : AppTheme.error,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      disabledBackgroundColor: AppTheme.surface,
                      disabledForegroundColor: AppTheme.textSecondary,
                    ),
                    child: Text(
                      'REVIEW ${isBuy ? 'BUY' : 'SELL'} ORDER',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1),
                    ),
                  ),
                ),

                if (isQtyEmptyOrZero)
                  Container(
                    margin: const EdgeInsets.only(top: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.error.withOpacity(0.1),
                      border: Border.all(color: AppTheme.error.withOpacity(0.5)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: AppTheme.error, size: 18),
                        const SizedBox(width: 8),
                        const Expanded(child: Text('Enter a valid quantity to continue', style: TextStyle(color: AppTheme.error, fontSize: 12))),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => const Center(child: Text('Error loading stock')),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isLive = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: AppTheme.textSecondary)),
        Row(
          children: [
            Text(value, style: TextStyle(fontWeight: isLive ? FontWeight.bold : FontWeight.normal, color: isLive ? AppTheme.success : Colors.white)),
            if (isLive) ...[
              const SizedBox(width: 8),
              const Icon(Icons.circle, color: AppTheme.success, size: 8),
            ]
          ],
        ),
      ],
    );
  }
}

class MockSparklinePainter extends CustomPainter {
  final Color color;
  MockSparklinePainter({required this.color});
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
      
    final path = Path();
    path.moveTo(0, size.height * 0.8);
    path.lineTo(size.width * 0.2, size.height * 0.6);
    path.lineTo(size.width * 0.4, size.height * 0.7);
    path.lineTo(size.width * 0.6, size.height * 0.3);
    path.lineTo(size.width * 0.8, size.height * 0.5);
    path.lineTo(size.width, size.height * 0.1);
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
