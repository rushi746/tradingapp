import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math' as math;
import 'package:tradingapp/models/watchlist.dart';
import '../providers/watchlist_provider.dart';
import '../providers/market_provider.dart';
import '../models/stock.dart';
import '../theme/app_theme.dart';
import 'market_screen.dart'; // for StockRow reused logic or similar, but here we have a specific design

class WatchlistScreen extends ConsumerWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watchlists = ref.watch(watchlistProvider);
    final selectedId = ref.watch(selectedWatchlistIdProvider);
    final selectedWatchlist = watchlists.firstWhere((w) => w.id == selectedId,
        orElse: () => watchlists.first);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Watchlists',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
            Text('Manage your watchlists and track your stocks',
                style: TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add_circle, color: AppTheme.primary),
            label: const Text('New Watchlist',
                style: TextStyle(color: AppTheme.primary)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Watchlist Tabs
          SizedBox(
            height: 75,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: watchlists.length,
              itemBuilder: (context, index) {
                final watchlist = watchlists[index];
                final isSelected = watchlist.id == selectedId;
                return Padding(
                  padding: const EdgeInsets.only(right: 12.0),
                  child: InkWell(
                    onTap: () => ref
                        .read(selectedWatchlistIdProvider.notifier)
                        .state = watchlist.id,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primary.withOpacity(0.1)
                            : AppTheme.surface,
                        border: Border.all(
                            color: isSelected
                                ? AppTheme.primary
                                : Colors.transparent),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            index == 0
                                ? Icons.star
                                : (index == 3 ? Icons.favorite : Icons.folder),
                            color: isSelected
                                ? AppTheme.primary
                                : (index == 3
                                    ? Colors.redAccent
                                    : AppTheme.success),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(watchlist.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              Text('${watchlist.symbols.length} Stocks',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textSecondary)),
                            ],
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.more_vert,
                              size: 16, color: AppTheme.textSecondary),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Watchlist Content
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(selectedWatchlist.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18),
                                        overflow: TextOverflow.ellipsis),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.edit,
                                      size: 16, color: AppTheme.primary),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text('${selectedWatchlist.symbols.length} Stocks',
                                  style: TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 12)),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            TextButton.icon(
                              onPressed: () => _showAddStockPicker(
                                  context, ref, selectedWatchlist),
                              icon: const Icon(Icons.add,
                                  color: AppTheme.primary, size: 18),
                              label: const Text('Add Stock',
                                  style: TextStyle(color: AppTheme.primary)),
                            ),
                            TextButton.icon(
                              onPressed: () {},
                              icon: const Icon(Icons.delete_outline,
                                  color: AppTheme.error, size: 18),
                              label: const Text('Delete',
                                  style: TextStyle(color: AppTheme.error)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Table Area
                  Expanded(
                    child: Column(
                      children: [
                        // Table Headers
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16.0, vertical: 8.0),
                          child: Row(
                            children: [
                              const SizedBox(width: 32), // Drag handle space
                              Expanded(
                                  flex: 3,
                                  child: Text('Symbol',
                                      style: TextStyle(
                                          color: AppTheme.textSecondary,
                                          fontSize: 12))),
                              Expanded(
                                  flex: 2,
                                  child: Text('LTP',
                                      style: TextStyle(
                                          color: AppTheme.textSecondary,
                                          fontSize: 12),
                                      textAlign: TextAlign.right)),
                              Expanded(
                                  flex: 2,
                                  child: Text('Chg / %',
                                      style: TextStyle(
                                          color: AppTheme.textSecondary,
                                          fontSize: 12),
                                      textAlign: TextAlign.right)),
                              const SizedBox(width: 32), // Delete icon space
                            ],
                          ),
                        ),
                        const Divider(color: AppTheme.surface, height: 1),

                        // Reorderable List
                        Expanded(
                          child: ReorderableListView.builder(
                            itemCount: selectedWatchlist.symbols.length,
                            onReorder: (oldIndex, newIndex) {
                              ref.read(watchlistProvider.notifier).reorderStock(
                                  selectedWatchlist.id, oldIndex, newIndex);
                            },
                            itemBuilder: (context, index) {
                              final symbol = selectedWatchlist.symbols[index];
                              return WatchlistRow(
                                key: ValueKey(symbol),
                                symbol: symbol,
                                watchlistId: selectedWatchlist.id,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Add Stock Button (Dashed border simulation)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: InkWell(
                      onTap: () =>
                          _showAddStockPicker(context, ref, selectedWatchlist),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: AppTheme.primary.withOpacity(0.5),
                              style: BorderStyle.solid),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.add, color: AppTheme.primary),
                            const SizedBox(width: 8),
                            const Text('Add Stock to Watchlist',
                                style: TextStyle(
                                    color: AppTheme.primary,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddStockPicker(
      BuildContext context, WidgetRef ref, Watchlist watchlist) {
    final allStocks = ref
        .read(marketDataServiceProvider)
        .currentStocks
        .map((s) => s.symbol)
        .toList();
    final availableStocks =
        allStocks.where((s) => !watchlist.symbols.contains(s)).toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Add Stock',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 16),
              if (availableStocks.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Text('All stocks are already in this watchlist!',
                      style: TextStyle(color: AppTheme.textSecondary)),
                )
              else
                Expanded(
                  child: ListView.builder(
                    itemCount: availableStocks.length,
                    itemBuilder: (context, index) {
                      final symbol = availableStocks[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.surface,
                          child: ClipOval(
                            child: Image.asset(
                              'assets/${symbol.toLowerCase()}.png',
                              width: 32,
                              height: 32,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Text(symbol[0],
                                  style: const TextStyle(color: AppTheme.primary)),
                            ),
                          ),
                        ),
                        title: Text(symbol,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        trailing: IconButton(
                          icon: const Icon(Icons.add_circle_outline,
                              color: AppTheme.success),
                          onPressed: () {
                            ref
                                .read(watchlistProvider.notifier)
                                .addStock(watchlist.id, symbol);
                            Navigator.pop(context);
                          },
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class WatchlistRow extends ConsumerStatefulWidget {
  final String symbol;
  final String watchlistId;
  const WatchlistRow(
      {super.key, required this.symbol, required this.watchlistId});

  @override
  ConsumerState<WatchlistRow> createState() => _WatchlistRowState();
}

class _WatchlistRowState extends ConsumerState<WatchlistRow> {
  Color _bgColor = Colors.transparent;
  double _lastLtp = 0;

  @override
  Widget build(BuildContext context) {
    final stocksAsyncValue = ref.watch(marketStocksProvider);

    return stocksAsyncValue.when(
      data: (stocks) {
        final stock = stocks.firstWhere((s) => s.symbol == widget.symbol,
            orElse: () => Stock(
                symbol: widget.symbol,
                name: 'Unknown',
                ltp: 0,
                previousClose: 0));

        // Trigger flash on update
        if (_lastLtp != 0 && _lastLtp != stock.ltp) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _bgColor = stock.ltp > _lastLtp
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
        _lastLtp = stock.ltp;

        final isPositive = stock.isPositive;
        final color = isPositive ? AppTheme.success : AppTheme.error;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          color: _bgColor,
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Row(
            children: [
              const Icon(Icons.drag_indicator,
                  color: AppTheme.textSecondary, size: 20),
              const SizedBox(width: 8),
              // Logo
              CircleAvatar(
                backgroundColor: AppTheme.surface,
                radius: 14,
                child: ClipOval(
                  child: Image.asset(
                    'assets/${stock.symbol.toLowerCase()}.png',
                    width: 28,
                    height: 28,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Text(
                      stock.symbol[0],
                      style: TextStyle(
                          color: color, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Symbol & Name
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(stock.symbol,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 2),
                    Text(stock.name,
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 12),
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              // LTP
              Expanded(
                flex: 2,
                child: Text(
                  stock.ltp.toStringAsFixed(2),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 12),
                  textAlign: TextAlign.right,
                ),
              ),
              // Change & %
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${stock.isPositive ? '+' : ''}${stock.change.toStringAsFixed(2)}',
                      style: TextStyle(color: color, fontSize: 12),
                      textAlign: TextAlign.right,
                    ),
                    Text(
                      '(${stock.isPositive ? '+' : ''}${stock.changePercent.toStringAsFixed(2)}%)',
                      style: TextStyle(color: color, fontSize: 12),
                      textAlign: TextAlign.right,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Delete Button
              InkWell(
                onTap: () {
                  ref
                      .read(watchlistProvider.notifier)
                      .removeStock(widget.watchlistId, widget.symbol);
                },
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                        color: AppTheme.textSecondary.withOpacity(0.2)),
                  ),
                  child: const Icon(Icons.close,
                      size: 16, color: AppTheme.textSecondary),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox(
          height: 60, child: Center(child: CircularProgressIndicator())),
      error: (err, stack) => const SizedBox(),
    );
  }
}
