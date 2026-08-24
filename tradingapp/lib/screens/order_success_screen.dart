import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/navigation_provider.dart';

class OrderSuccessScreen extends ConsumerWidget {
  final String symbol;
  final bool isBuy;
  final int quantity;
  final double executionPrice;
  final double previousBalance;
  final double newBalance;
  final int totalHoldings;

  const OrderSuccessScreen({
    super.key,
    required this.symbol,
    required this.isBuy,
    required this.quantity,
    required this.executionPrice,
    required this.previousBalance,
    required this.newBalance,
    required this.totalHoldings,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹ ');
    final orderValue = quantity * executionPrice;
    final charges = 20.00; // Mock charges
    final totalAmount = orderValue + charges;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Success Icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.success.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: AppTheme.success, size: 48),
            ),
            const SizedBox(height: 16),
            const Text('Order Placed Successfully!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
            const SizedBox(height: 8),
            Text('Your order has been executed at market price.', style: TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 16),
            
            // Order ID
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Order ID: 20250822-001245', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  const SizedBox(width: 8),
                  Icon(Icons.copy, size: 14, color: AppTheme.textSecondary),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Order Details Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.textSecondary.withOpacity(0.1)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppTheme.surface,
                        child: ClipOval(
                          child: Image.asset(
                            'assets/${symbol.toLowerCase()}.png',
                            width: 32,
                            height: 32,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Text(symbol[0], style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(symbol, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            Row(
                              children: [
                                Text('NSE', style: TextStyle(color: AppTheme.textSecondary, fontSize: 10)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(currencyFormat.format(executionPrice), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const Text('+24.65 (+0.86%)', style: TextStyle(color: AppTheme.success, fontSize: 10)), // Mock data to match UI
                        ],
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Divider(color: AppTheme.textSecondary, height: 1),
                  ),
                  _buildRow('Order Type', Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: isBuy ? AppTheme.success.withOpacity(0.2) : AppTheme.error.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(isBuy ? 'BUY' : 'SELL', style: TextStyle(color: isBuy ? AppTheme.success : AppTheme.error, fontSize: 10, fontWeight: FontWeight.bold)),
                  )),
                  const SizedBox(height: 12),
                  _buildRow('Quantity', Text(quantity.toString(), style: const TextStyle(fontWeight: FontWeight.bold))),
                  const SizedBox(height: 12),
                  _buildRow('Price (At Execution)', Text(currencyFormat.format(executionPrice), style: const TextStyle(fontWeight: FontWeight.bold))),
                  const SizedBox(height: 12),
                  _buildRow('Order Value', Text(currencyFormat.format(orderValue), style: const TextStyle(fontWeight: FontWeight.bold))),
                  const SizedBox(height: 12),
                  _buildRow('Charges ⓘ', Text(currencyFormat.format(charges), style: const TextStyle(fontWeight: FontWeight.bold))),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(color: AppTheme.textSecondary, height: 1),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Amount', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(currencyFormat.format(totalAmount), style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.success)),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Updated Balance Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.textSecondary.withOpacity(0.1)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.account_balance_wallet_outlined, color: AppTheme.success, size: 18),
                      const SizedBox(width: 8),
                      const Text('Updated Balance & Holdings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Available Balance', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                            const SizedBox(height: 4),
                            Text(currencyFormat.format(newBalance), style: const TextStyle(color: AppTheme.success, fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text('Previous: ${currencyFormat.format(previousBalance)}', style: TextStyle(color: AppTheme.textSecondary, fontSize: 10)),
                          ],
                        ),
                      ),
                      Container(width: 1, height: 40, color: AppTheme.textSecondary.withOpacity(0.2)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('$symbol Holdings', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                            const SizedBox(height: 4),
                            Text('$totalHoldings Shares', style: const TextStyle(color: AppTheme.success, fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text('Avg. Price: ${currencyFormat.format(executionPrice)}', style: TextStyle(color: AppTheme.textSecondary, fontSize: 10)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Info Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.textSecondary.withOpacity(0.1)),
              ),
              child: Row(
                children: [
                  const Text('🚀', style: TextStyle(fontSize: 24)),
                  const SizedBox(width: 16),
                  const Expanded(child: Text('Great! You\'ve taken a step towards building your portfolio.', style: TextStyle(fontSize: 12))),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      ref.read(bottomNavIndexProvider.notifier).state = 3; // Holdings is index 3
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    }, // Navigate to holdings
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primary,
                      side: const BorderSide(color: AppTheme.primary),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.pie_chart, size: 18),
                        const SizedBox(width: 8),
                        const Text('VIEW HOLDINGS', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      ref.read(bottomNavIndexProvider.notifier).state = 0; // Market is index 0
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    }, // Back to market
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.arrow_outward, size: 18),
                        const SizedBox(width: 8),
                        const Text('BACK TO MARKET', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, Widget child) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: AppTheme.textSecondary)),
        child,
      ],
    );
  }
}
