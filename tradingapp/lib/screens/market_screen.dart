import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/market_provider.dart';
import '../models/stock.dart';
import '../theme/app_theme.dart';

class MarketScreen extends ConsumerWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stocksAsyncValue = ref.watch(marketStocksProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Market Overview', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
            Row(
              children: [
                Text('Live prices of 10 stocks', style: TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
                const SizedBox(width: 8),
                const Icon(Icons.circle, color: AppTheme.success, size: 10),
                const SizedBox(width: 4),
                const Text('Live', style: TextStyle(fontSize: 14, color: AppTheme.success)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.tune), onPressed: () {}),
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
        ],
      ),
      body: stocksAsyncValue.when(
        data: (stocks) {
          return ListView.builder(
            itemCount: stocks.length + 1, // +1 for the header
            itemBuilder: (context, index) {
              if (index == 0) {
                return _buildIndicesHeader();
              }
              return StockRow(stock: stocks[index - 1]);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildIndicesHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildIndexCard('NIFTY 50', '24,583.95', '+152.35 (+0.62%)'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildIndexCard('SENSEX', '80,448.22', '+312.18 (+0.39%)'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('MARKET STATUS', style: TextStyle(color: AppTheme.textSecondary, fontSize: 10)),
                      const SizedBox(height: 8),
                      const Text('Open', style: TextStyle(color: AppTheme.success, fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 4),
                      Text('09:41:23 AM', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('All Stocks (10)', style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
              Row(
                children: [
                  Text('Sort by: A-Z', style: TextStyle(color: AppTheme.primary, fontSize: 14)),
                  Icon(Icons.keyboard_arrow_down, color: AppTheme.primary, size: 16),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIndexCard(String title, String value, String change) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 4),
          Text(change, style: const TextStyle(color: AppTheme.success, fontSize: 12)),
        ],
      ),
    );
  }
}

class StockRow extends StatefulWidget {
  final Stock stock;
  const StockRow({super.key, required this.stock});

  @override
  State<StockRow> createState() => _StockRowState();
}

class _StockRowState extends State<StockRow> {
  Color _bgColor = Colors.transparent;
  
  @override
  void didUpdateWidget(covariant StockRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stock.ltp != widget.stock.ltp) {
      // Trigger flash
      setState(() {
        _bgColor = widget.stock.ltp > oldWidget.stock.ltp 
            ? AppTheme.success.withOpacity(0.3)
            : AppTheme.error.withOpacity(0.3);
      });
      
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          setState(() {
            _bgColor = Colors.transparent;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPositive = widget.stock.isPositive;
    final color = isPositive ? AppTheme.success : AppTheme.error;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      color: _bgColor,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        children: [
          // Logo
          CircleAvatar(
            backgroundColor: AppTheme.surface,
            child: ClipOval(
              child: Image.asset(
                'assets/${widget.stock.symbol.toLowerCase()}.png',
                width: 32,
                height: 32,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Text(
                  widget.stock.symbol[0],
                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Name and Symbol
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.stock.symbol, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 4),
                Text('NSE', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          // Price and Change
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                widget.stock.ltp.toStringAsFixed(2),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Text(
                '${isPositive ? '+' : ''}${widget.stock.change.toStringAsFixed(2)} (${isPositive ? '+' : ''}${widget.stock.changePercent.toStringAsFixed(2)}%)',
                style: TextStyle(color: color, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(width: 16),
          // Dot indicator
          Icon(Icons.circle, color: color, size: 10),
        ],
      ),
    );
  }
}
