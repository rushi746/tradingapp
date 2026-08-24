import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math' as math;
import 'package:intl/intl.dart';
import '../providers/portfolio_provider.dart';
import '../providers/market_provider.dart';
import '../models/holding.dart';
import '../models/stock.dart';
import '../theme/app_theme.dart';
import 'trade_screen.dart';

class HoldingsScreen extends ConsumerStatefulWidget {
  const HoldingsScreen({super.key});

  @override
  ConsumerState<HoldingsScreen> createState() => _HoldingsScreenState();
}

class _HoldingsScreenState extends ConsumerState<HoldingsScreen> {
  final _currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹ ');

  String _activeSort = 'P&L %';

  @override
  Widget build(BuildContext context) {
    final rawHoldings = ref.watch(holdingsProvider);
    final stocksAsyncValue = ref.watch(marketStocksProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Holdings',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
            Text('Track your portfolio and P&L in realtime',
                style: TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(icon: const Icon(Icons.tune), onPressed: () {}),
        ],
      ),
      body: stocksAsyncValue.when(
        data: (stocks) {
          if (rawHoldings.isEmpty) {
            return _buildEmptyState();
          }

          double totalInvested = 0;
          double currentTotalValue = 0;

          // Calculate Aggregates
          for (var holding in rawHoldings) {
            totalInvested += holding.totalInvested;
            final stock = stocks.firstWhere((s) => s.symbol == holding.symbol,
                orElse: () => Stock(
                    symbol: holding.symbol,
                    name: '',
                    ltp: holding.averageCost,
                    previousClose: holding.averageCost));
            currentTotalValue += holding.quantity * stock.ltp;
          }

          double totalPnL = currentTotalValue - totalInvested;
          double totalPnLPercent = (totalPnL / totalInvested) * 100;
          bool isOverallPositive = totalPnL >= 0;

          // Sort Holdings
          List<Holding> sortedHoldings = List.from(rawHoldings);
          sortedHoldings.sort((a, b) {
            final stockA = stocks.firstWhere((s) => s.symbol == a.symbol,
                orElse: () => Stock(
                    symbol: a.symbol,
                    name: '',
                    ltp: a.averageCost,
                    previousClose: a.averageCost));
            final stockB = stocks.firstWhere((s) => s.symbol == b.symbol,
                orElse: () => Stock(
                    symbol: b.symbol,
                    name: '',
                    ltp: b.averageCost,
                    previousClose: b.averageCost));

            final valA = a.quantity * stockA.ltp;
            final valB = b.quantity * stockB.ltp;

            final pnlA = valA - a.totalInvested;
            final pnlB = valB - b.totalInvested;

            final pnlPercentA = (pnlA / a.totalInvested) * 100;
            final pnlPercentB = (pnlB / b.totalInvested) * 100;

            switch (_activeSort) {
              case 'P&L %':
                return pnlPercentB.compareTo(pnlPercentA); // Descending
              case 'P&L ₹':
                return pnlB.compareTo(pnlA);
              case 'Current Value':
                return valB.compareTo(valA);
              case 'Symbol':
                return a.symbol.compareTo(b.symbol); // Ascending
              default:
                return pnlPercentB.compareTo(pnlPercentA);
            }
          });

          return Column(
            children: [
              // Summary Card
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: AppTheme.textSecondary.withOpacity(0.1)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text('Total Invested',
                                  style: TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 12)),
                              const SizedBox(width: 4),
                              //
                            ],
                          ),
                          const SizedBox(height: 8),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(_currencyFormat.format(totalInvested),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16)),
                          ),
                        ],
                      ),
                    ),
                    Container(
                        width: 1,
                        height: 40,
                        color: AppTheme.textSecondary.withOpacity(0.2)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Current Value',
                              style: TextStyle(
                                  color: AppTheme.textSecondary, fontSize: 12)),
                          const SizedBox(height: 8),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                                _currencyFormat.format(currentTotalValue),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16)),
                          ),
                        ],
                      ),
                    ),
                    Container(
                        width: 1,
                        height: 40,
                        color: AppTheme.textSecondary.withOpacity(0.2)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total P&L',
                              style: TextStyle(
                                  color: AppTheme.textSecondary, fontSize: 12)),
                          const SizedBox(height: 8),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(_currencyFormat.format(totalPnL),
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: isOverallPositive
                                        ? AppTheme.success
                                        : AppTheme.error)),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                                '(${isOverallPositive ? '+' : ''}${totalPnLPercent.toStringAsFixed(2)}%)',
                                style: TextStyle(
                                    color: isOverallPositive
                                        ? AppTheme.success
                                        : AppTheme.error,
                                    fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Sort Chips
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      const Text('Sort by',
                          style:
                              TextStyle(color: AppTheme.primary, fontSize: 14)),
                      const SizedBox(width: 12),
                      _buildSortChip('P&L %'),
                      const SizedBox(width: 8),
                      _buildSortChip('P&L ₹'),
                      const SizedBox(width: 8),
                      _buildSortChip('Current Value'),
                      const SizedBox(width: 8),
                      _buildSortChip('Symbol'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Table Area with Horizontal Scroll
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: math.max(MediaQuery.of(context).size.width, 600),
                    child: Column(
                      children: [
                        // Table Headers
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16.0, vertical: 8.0),
                          child: Row(
                            children: [
                              Expanded(
                                  flex: 3,
                                  child: Text('Symbol',
                                      style: TextStyle(
                                          color: AppTheme.textSecondary,
                                          fontSize: 12))),
                              Expanded(
                                  flex: 2,
                                  child: Text('Qty / Cost',
                                      style: TextStyle(
                                          color: AppTheme.textSecondary,
                                          fontSize: 12),
                                      textAlign: TextAlign.center)),
                              Expanded(
                                  flex: 2,
                                  child: Text('LTP',
                                      style: TextStyle(
                                          color: AppTheme.textSecondary,
                                          fontSize: 12),
                                      textAlign: TextAlign.right)),
                              Expanded(
                                  flex: 2,
                                  child: Text('Value',
                                      style: TextStyle(
                                          color: AppTheme.textSecondary,
                                          fontSize: 12),
                                      textAlign: TextAlign.right)),
                              Expanded(
                                  flex: 2,
                                  child: Text('P&L / %',
                                      style: TextStyle(
                                          color: AppTheme.textSecondary,
                                          fontSize: 12),
                                      textAlign: TextAlign.right)),
                              const SizedBox(width: 16),
                            ],
                          ),
                        ),
                        const Divider(color: AppTheme.surface, height: 1),

                        // Holdings List
                        Expanded(
                          child: ListView.builder(
                            itemCount: sortedHoldings.length,
                            itemBuilder: (context, index) {
                              final holding = sortedHoldings[index];
                              final stock = stocks.firstWhere(
                                  (s) => s.symbol == holding.symbol,
                                  orElse: () => Stock(
                                      symbol: holding.symbol,
                                      name: '',
                                      ltp: holding.averageCost,
                                      previousClose: holding.averageCost));

                              return HoldingRow(
                                  key: ValueKey(holding.symbol),
                                  holding: holding,
                                  stock: stock);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) =>
            const Center(child: Text('Error loading market data')),
      ),
    );
  }

  Widget _buildSortChip(String label) {
    bool isSelected = _activeSort == label;
    return InkWell(
      onTap: () => setState(() => _activeSort = label),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color:
              isSelected ? AppTheme.primary.withOpacity(0.1) : AppTheme.surface,
          border: Border.all(
              color: isSelected ? AppTheme.primary : Colors.transparent),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Text(label,
                style: TextStyle(
                    color:
                        isSelected ? AppTheme.primary : AppTheme.textSecondary,
                    fontSize: 12)),
            if (isSelected) ...[
              const SizedBox(width: 4),
              Icon(
                  label == 'Symbol' ? Icons.arrow_upward : Icons.arrow_downward,
                  color: AppTheme.primary,
                  size: 12),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(Icons.shopping_bag_outlined,
                size: 48, color: AppTheme.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('No holdings yet?',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(
                      'Start investing to see your holdings and track your performance.',
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(width: 16),
            OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primary,
                side: const BorderSide(color: AppTheme.primary),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.trending_up, size: 16),
                  SizedBox(width: 8),
                  Text('Explore Market'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HoldingRow extends StatefulWidget {
  final Holding holding;
  final Stock stock;

  const HoldingRow({super.key, required this.holding, required this.stock});

  @override
  State<HoldingRow> createState() => _HoldingRowState();
}

class _HoldingRowState extends State<HoldingRow> {
  final _currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹ ');
  Color _bgColor = Colors.transparent;
  double _lastLtp = 0;

  @override
  Widget build(BuildContext context) {
    if (_lastLtp != 0 && _lastLtp != widget.stock.ltp) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _bgColor = widget.stock.ltp > _lastLtp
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
      });
    }
    _lastLtp = widget.stock.ltp;

    double currentValue = widget.holding.quantity * widget.stock.ltp;
    double pnl = currentValue - widget.holding.totalInvested;
    double pnlPercent = (pnl / widget.holding.totalInvested) * 100;
    bool isPositivePnl = pnl >= 0;
    Color pnlColor = isPositivePnl ? AppTheme.success : AppTheme.error;

    return InkWell(
      onTap: () {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) =>
                    TradeScreen(initialSymbol: widget.stock.symbol)));
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        color: _bgColor,
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          children: [
            // Symbol & Logo
            Expanded(
              flex: 3,
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppTheme.surface,
                    radius: 16,
                    child: ClipOval(
                      child: Image.asset(
                        'assets/${widget.stock.symbol.toLowerCase()}.png',
                        width: 32,
                        height: 32,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Text(
                            widget.stock.symbol[0],
                            style: const TextStyle(
                                color: AppTheme.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.stock.symbol,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 12),
                            overflow: TextOverflow.ellipsis),
                        Text('NSE',
                            style: TextStyle(
                                color: AppTheme.textSecondary, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Qty / Avg Cost
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(widget.holding.quantity.toString(),
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 12)),
                  Text(_currencyFormat.format(widget.holding.averageCost),
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 12)),
                ],
              ),
            ),
            // LTP
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(_currencyFormat.format(widget.stock.ltp),
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 12)),
                  Text(
                      '${widget.stock.isPositive ? '+' : ''}${widget.stock.change.toStringAsFixed(2)}',
                      style: TextStyle(
                          color: widget.stock.isPositive
                              ? AppTheme.success
                              : AppTheme.error,
                          fontSize: 12)),
                ],
              ),
            ),
            // Current Value
            Expanded(
              flex: 2,
              child: Text(_currencyFormat.format(currentValue),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 12),
                  textAlign: TextAlign.right),
            ),
            // P&L
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                      '${isPositivePnl ? '+' : ''}${_currencyFormat.format(pnl)}',
                      style: TextStyle(
                          color: pnlColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12)),
                  Text(
                      '(${isPositivePnl ? '+' : ''}${pnlPercent.toStringAsFixed(2)}%)',
                      style: TextStyle(color: pnlColor, fontSize: 12)),
                ],
              ),
            ),
            // Arrow
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right,
                color: AppTheme.textSecondary, size: 16),
          ],
        ),
      ),
    );
  }
}
