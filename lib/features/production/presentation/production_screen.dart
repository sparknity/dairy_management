import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/production_batch.dart';
import '../../navigation/presentation/dairy_bottom_navigation.dart';
import '../../khata/presentation/khata_hub_screen.dart';
import '../../more/presentation/more_menu_screen.dart';
import 'production_batch_history_screen.dart';

class ProductionScreen extends StatefulWidget {
  const ProductionScreen({
    super.key,
    required this.onHome,
    required this.onCollect,
  });

  final VoidCallback onHome;
  final VoidCallback onCollect;

  @override
  State<ProductionScreen> createState() => _ProductionScreenState();
}

class _ProductionScreenState extends State<ProductionScreen> {
  static const _green = Color(0xFF2E6B50);
  static const _ink = Color(0xFF17212B);
  static const _muted = Color(0xFF51606A);
  static const _border = Color(0xFFD8DEDA);
  static const _products = ['Dahi', 'Paneer', 'Cream', 'Loni', 'Ghee'];

  final _milkUsedController = TextEditingController(text: '100');
  final _directSaleQuantityController = TextEditingController(text: '185');
  final _outputController = TextEditingController(text: '18.0');
  final _lossController = TextEditingController(text: '2.0');
  final _saleNoteController = TextEditingController(
    text: 'Direct dairy counter',
  );
  final Map<String, double> _milkStock = {'Cow Milk': 145, 'Buffalo Milk': 90};
  final Map<String, double> _directSaleTankStock = {
    'Cow Milk': 310,
    'Buffalo Milk': 260,
  };
  final Map<String, double> _productStock = {
    'Dahi': 20,
    'Paneer': 30,
    'Cream': 12,
    'Loni': 10,
    'Ghee': 6,
  };
  final List<ProductionBatch> _history = List.of(sampleProductionBatches);
  int _batchNumber = 5;
  int _directEntryNumber = 3;

  String _selectedProduct = 'Paneer';
  String _selectedMilk = 'Cow Milk';
  String _selectedDirectSaleTank = 'Cow Milk';
  bool _directSale = false;

  double get _stock => _milkStock[_selectedMilk] ?? 0;
  double get _directSaleTankQuantity =>
      double.tryParse(_directSaleQuantityController.text) ?? 0;
  double get _directSaleTankRemaining => math.max(
    0,
    (_directSaleTankStock[_selectedDirectSaleTank] ?? 0) -
        _directSaleTankQuantity,
  );
  double get _selectedDirectSaleStock =>
      _directSaleTankStock[_selectedDirectSaleTank] ?? 0;
  double get _milkUsed => double.tryParse(_milkUsedController.text) ?? 0;
  double get _output => double.tryParse(_outputController.text) ?? 0;
  double get _projectedStock => math.max(0, _stock - _milkUsed);
  double get _yield => _milkUsed <= 0 ? 0 : _output / _milkUsed * 100;

  @override
  void dispose() {
    _milkUsedController.dispose();
    _directSaleQuantityController.dispose();
    _outputController.dispose();
    _lossController.dispose();
    _saleNoteController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 68),
          content: Text(message),
        ),
      );
  }

  void _openMoreMenu() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MoreMenuScreen(
          onNavigate: (tab) {
            if (tab == DairyNavigationTab.more) return;
            Navigator.of(context).pop();
            if (tab == DairyNavigationTab.home) {
              widget.onHome();
            } else if (tab == DairyNavigationTab.collect) {
              widget.onCollect();
            } else if (tab == DairyNavigationTab.khata) {
              _openKhataHub();
            }
          },
        ),
      ),
    );
  }

  void _openKhataHub() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => KhataHubScreen(
          onNavigate: (destination) {
            if (destination == DairyNavigationTab.khata) return;
            final navigator = Navigator.of(context);
            navigator.pop();
            if (destination == DairyNavigationTab.home) {
              widget.onHome();
            } else if (destination == DairyNavigationTab.collect) {
              widget.onCollect();
            } else if (destination == DairyNavigationTab.more) {
              _openMoreMenu();
            }
          },
        ),
      ),
    );
  }

  void _selectMilk(String milk) {
    setState(() => _selectedMilk = milk);
  }

  void _selectDirectSaleTank(String milk) {
    setState(() => _selectedDirectSaleTank = milk);
  }

  void _setDirectSaleQuantity(double quantity) {
    setState(() {
      _directSaleQuantityController.text = quantity.toStringAsFixed(0);
    });
  }

  void _saveEntry() {
    if (_directSale) {
      _saveDirectSale();
      return;
    }

    final used = _milkUsed;
    if (used <= 0 || used > _stock) {
      _showMessage(
        'Enter milk quantity between 0 and ${_stock.toStringAsFixed(0)} L.',
      );
      return;
    }

    if (_output <= 0) {
      _showMessage('Enter actual product output.');
      return;
    }

    final output = _output;
    final loss = double.tryParse(_lossController.text) ?? 0;
    final product = _selectedProduct;
    final milk = _selectedMilk;
    final now = DateTime.now();
    setState(() {
      _milkStock[milk] = _stock - used;
      _productStock[product] = (_productStock[product] ?? 0) + output;
      _history.insert(
        0,
        ProductionBatch(
          category: product,
          reference: 'Batch #B-${_batchNumber.toString().padLeft(2, '0')}',
          time: TimeOfDay.fromDateTime(now).format(context),
          source: '${_formatQuantity(used)} L $milk',
          result:
              '${output.toStringAsFixed(1)} ${_productUnit(product)} $product${loss > 0 ? ' • ${loss.toStringAsFixed(1)} L loss' : ''}',
          milkUsedLiters: used,
          outputQuantity: output,
          outputUnit: _productUnit(product),
          date: now,
          badge: _milkUsed > 0 ? '${(_yield).round()}% Yield' : null,
          badgeKind: 'yield',
        ),
      );
      _batchNumber++;
      _resetEntryFields();
    });
    _showMessage('Production saved for this session.');
  }

  void _saveDirectSale() {
    final sold = _directSaleTankQuantity;
    if (sold <= 0 || sold > _selectedDirectSaleStock) {
      _showMessage(
        'Enter a quantity between 0 and ${_selectedDirectSaleStock.toStringAsFixed(0)} L.',
      );
      return;
    }

    final tank = _selectedDirectSaleTank;
    final note = _saleNoteController.text.trim();
    final now = DateTime.now();
    setState(() {
      _directSaleTankStock[tank] = _selectedDirectSaleStock - sold;
      _history.insert(
        0,
        ProductionBatch(
          category: 'Direct Milk Sale',
          reference:
              'Entry #D-${_directEntryNumber.toString().padLeft(2, '0')}',
          time: TimeOfDay.fromDateTime(now).format(context),
          source: '${sold.toStringAsFixed(0)} L $tank',
          result: 'moved to direct retail${note.isEmpty ? '' : ' • $note'}',
          milkUsedLiters: sold,
          outputQuantity: 0,
          outputUnit: 'L',
          date: now,
          badge: 'Allocated',
          badgeKind: 'allocated',
        ),
      );
      _directEntryNumber++;
      _directSaleQuantityController.clear();
    });
    _showMessage('Direct milk sale recorded for this session.');
  }

  void _resetEntryFields() {
    _milkUsedController.clear();
    _outputController.clear();
    _lossController.clear();
  }

  void _showHistory() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ProductionBatchHistoryScreen(batches: List.unmodifiable(_history)),
      ),
    );
  }

  String _formatQuantity(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      body: SafeArea(
        child: CustomPaint(
          painter: _ProductionDotPainter(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final panelWidth = math.min(constraints.maxWidth - 32, 440.0);
              final panelHeight = math.min(constraints.maxHeight - 64, 720.0);
              return Padding(
                padding: const EdgeInsets.fromLTRB(6, 18, 6, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 20,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _directSale
                                ? '14 · Produce — Direct Milk Sale'
                                : '13 · Produce — Make Product',
                            style: const TextStyle(
                              color: Color(0xFFA8AFAC),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: SizedBox(
                        width: panelWidth,
                        height: panelHeight,
                        child: _buildPanel(),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPanel() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFCFAF9),
        border: Border.all(
          color: _directSale
              ? const Color(0xFF6655FF)
              : const Color(0xFFD7DDDA),
          width: _directSale ? 3 : 1,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          _buildHeader(),
          _buildModeTabs(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_directSale) ...[
                    _buildDirectSaleCard(),
                    const SizedBox(height: 10),
                    _buildDirectSaleStockSummary(),
                  ] else ...[
                    const Text(
                      'Choose Product',
                      style: TextStyle(color: _ink, fontSize: 8),
                    ),
                    const SizedBox(height: 6),
                    _buildProductChips(),
                    const SizedBox(height: 12),
                    _buildMilkCard(),
                    const SizedBox(height: 12),
                    _buildOutputCard(),
                    const SizedBox(height: 10),
                    _buildStockSummary(),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 40,
                      child: ElevatedButton(
                        onPressed: _saveEntry,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _green,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: const StadiumBorder(),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check, size: 13),
                            SizedBox(width: 6),
                            Text(
                              'Save Production',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          DairyBottomNavigation(
            selectedTab: DairyNavigationTab.produce,
            onSelected: (tab) {
              ScaffoldMessenger.of(context).clearSnackBars();
              if (tab == DairyNavigationTab.home) {
                widget.onHome();
              } else if (tab == DairyNavigationTab.collect) {
                widget.onCollect();
              } else if (tab == DairyNavigationTab.khata) {
                _openKhataHub();
              } else if (tab == DairyNavigationTab.more) {
                _openMoreMenu();
              } else if (tab != DairyNavigationTab.produce) {
                _showMessage('${tab.label} is not connected yet.');
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 48,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11),
        child: Row(
          children: [
            Container(
              width: 31,
              height: 31,
              decoration: BoxDecoration(
                color: const Color(0xFFBCEBD8),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.inventory_2_outlined,
                color: _green,
                size: 16,
              ),
            ),
            const SizedBox(width: 9),
            const Expanded(
              child: Text(
                'Production',
                style: TextStyle(
                  color: _ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(
              height: 31,
              child: OutlinedButton.icon(
                onPressed: _showHistory,
                icon: const Icon(Icons.history, size: 12),
                label: const Text(
                  'History',
                  style: TextStyle(fontSize: 8, fontWeight: FontWeight.w600),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _ink,
                  side: const BorderSide(color: _border),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  shape: const StadiumBorder(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 2, 12, 0),
      child: Container(
        height: 38,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: const Color(0xFFE9E7E7),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            _ModeTab(
              label: 'Make Product',
              selected: !_directSale,
              onTap: () {
                ScaffoldMessenger.of(context).clearSnackBars();
                setState(() => _directSale = false);
              },
            ),
            _ModeTab(
              label: 'Direct Milk Sale',
              selected: _directSale,
              onTap: () {
                ScaffoldMessenger.of(context).clearSnackBars();
                setState(() => _directSale = true);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductChips() {
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _products.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final product = _products[index];
          final selected = _selectedProduct == product;
          return OutlinedButton(
            onPressed: () => setState(() => _selectedProduct = product),
            style: OutlinedButton.styleFrom(
              backgroundColor: selected ? _green : Colors.white,
              foregroundColor: selected ? Colors.white : _ink,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              side: BorderSide(color: selected ? _green : _border),
              shape: const StadiumBorder(),
            ),
            child: Text(
              product,
              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMilkCard() {
    return _card(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: PopupMenuButton<String>(
                  initialValue: _selectedMilk,
                  onSelected: _selectMilk,
                  padding: EdgeInsets.zero,
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'Cow Milk', child: Text('Cow Milk')),
                    PopupMenuItem(
                      value: 'Buffalo Milk',
                      child: Text('Buffalo Milk'),
                    ),
                  ],
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          _selectedMilk,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.keyboard_arrow_down, size: 15),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCE8FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_stock.toStringAsFixed(0)} L in stock',
                  style: const TextStyle(
                    color: Color(0xFF173B75),
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _directSale ? 'Milk for Sale' : 'Milk Used',
            style: const TextStyle(color: _ink, fontSize: 8),
          ),
          const SizedBox(height: 4),
          _numberField(
            key: const ValueKey('milkUsedInput'),
            controller: _milkUsedController,
            unit: 'L',
            width: 176,
            onChanged: () => setState(() {}),
          ),
        ],
      ),
    );
  }

  Widget _buildOutputCard() {
    final unit = _productUnit(_selectedProduct);
    return _card(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Actual Output',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDEBE9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Actual Entry',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _numberField(
            key: const ValueKey('actualOutputInput'),
            controller: _outputController,
            unit: unit,
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: 6),
          Text(
            'Yield: ${_yield.toStringAsFixed(0)}% (For review only)',
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 8),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 7),
            child: Divider(height: 1, color: Color(0xFFE9EBE8)),
          ),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Process Loss (Optional)',
                  style: TextStyle(color: _muted, fontSize: 8),
                ),
              ),
              SizedBox(
                width: 68,
                child: _numberField(
                  key: const ValueKey('processLossInput'),
                  controller: _lossController,
                  unit: 'L',
                  compact: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDirectSaleCard() {
    return _card(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Direct Tank Milk Sale',
            style: TextStyle(
              color: _ink,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _tankOption(milk: 'Cow Milk', stock: 310)),
              const SizedBox(width: 8),
              Expanded(child: _tankOption(milk: 'Buffalo Milk', stock: 260)),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Quantity Sold Directly',
            style: TextStyle(color: _ink, fontSize: 8),
          ),
          const SizedBox(height: 5),
          _numberField(
            key: const ValueKey('directSaleQuantityInput'),
            controller: _directSaleQuantityController,
            unit: 'L',
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              for (final (index, amount) in [50.0, 100.0, 150.0].indexed) ...[
                Expanded(
                  child: SizedBox(
                    height: 32,
                    child: OutlinedButton(
                      key: ValueKey('directSalePreset${amount.toInt()}'),
                      onPressed: () => _setDirectSaleQuantity(amount),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _ink,
                        side: const BorderSide(color: _border),
                        padding: EdgeInsets.zero,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        '${amount.toInt()} L',
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                if (index < 2) const SizedBox(width: 6),
              ],
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Note (Optional)',
            style: TextStyle(color: _ink, fontSize: 8),
          ),
          const SizedBox(height: 4),
          TextField(
            key: const ValueKey('directSaleNoteInput'),
            controller: _saleNoteController,
            style: const TextStyle(color: _ink, fontSize: 9),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF5F4F2),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(color: _border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(color: _border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(color: _green),
              ),
            ),
          ),
          const SizedBox(height: 9),
          const Row(
            children: [
              Icon(Icons.info_outline, size: 12, color: Color(0xFF164C91)),
              SizedBox(width: 5),
              Expanded(
                child: Text(
                  'Deducts raw milk straight from tank stock',
                  style: TextStyle(color: _muted, fontSize: 8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 40,
            child: ElevatedButton(
              onPressed: _saveEntry,
              style: ElevatedButton.styleFrom(
                backgroundColor: _green,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: const StadiumBorder(),
              ),
              child: const Text(
                'Record Direct Milk Sale',
                style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tankOption({required String milk, required double stock}) {
    final selected = _selectedDirectSaleTank == milk;
    final available = _directSaleTankStock[milk] ?? stock;
    return Material(
      color: selected ? const Color(0xFFEAF7F1) : Colors.white,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        key: ValueKey('directSaleTank$milk'),
        onTap: () => _selectDirectSaleTank(milk),
        borderRadius: BorderRadius.circular(9),
        child: Container(
          height: 60,
          padding: const EdgeInsets.fromLTRB(10, 8, 8, 7),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? _green : _border,
              width: selected ? 1.2 : 1,
            ),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      milk,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (selected)
                    const Icon(Icons.check_circle, color: _green, size: 13),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${available.toStringAsFixed(0)} L in tank',
                style: const TextStyle(color: _muted, fontSize: 8),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDirectSaleStockSummary() {
    final remaining = _directSaleTankRemaining.toStringAsFixed(0);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F4F2),
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Remaining $_selectedDirectSaleTank Tank: $remaining L',
              style: const TextStyle(
                color: _ink,
                fontSize: 9,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Icon(Icons.water_drop_outlined, size: 12, color: _green),
        ],
      ),
    );
  }

  Widget _buildStockSummary() {
    final summary = _directSale
        ? '${_selectedMilk.split(' ').first} Milk left: ${_projectedStock.toStringAsFixed(0)} L'
        : '${_selectedMilk.split(' ').first} Milk left: ${_projectedStock.toStringAsFixed(0)} L • $_selectedProduct stock: ${(_productStock[_selectedProduct] ?? 0).toStringAsFixed(0)} ${_productUnit(_selectedProduct)}';
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          summary,
          style: const TextStyle(color: _muted, fontSize: 8),
        ),
      ),
    );
  }

  Widget _numberField({
    required TextEditingController controller,
    required String unit,
    Key? key,
    double? width,
    bool compact = false,
    VoidCallback? onChanged,
  }) {
    return SizedBox(
      width: width,
      height: compact ? 32 : 52,
      child: TextField(
        key: key,
        controller: controller,
        textAlign: compact ? TextAlign.end : TextAlign.center,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
        ],
        onChanged: (_) => onChanged?.call(),
        style: TextStyle(
          color: _ink,
          fontSize: compact ? 9 : 26,
          fontWeight: FontWeight.w700,
        ),
        decoration: InputDecoration(
          suffixText: unit,
          suffixStyle: TextStyle(
            color: _ink,
            fontSize: compact ? 8 : 11,
            fontWeight: FontWeight.w500,
          ),
          filled: true,
          fillColor: const Color(0xFFF5F4F2),
          isDense: true,
          contentPadding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 12,
            vertical: compact ? 6 : 9,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(compact ? 6 : 9),
            borderSide: const BorderSide(color: _border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(compact ? 6 : 9),
            borderSide: const BorderSide(color: _border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(compact ? 6 : 9),
            borderSide: const BorderSide(color: _green),
          ),
        ),
      ),
    );
  }

  Widget _card({required Widget child, required EdgeInsets padding}) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }

  String _productUnit(String product) => product == 'Dahi' ? 'L' : 'kg';
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: _ProductionScreenState._ink,
              fontSize: 8,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductionDotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE2E6E2)
      ..style = PaintingStyle.fill;
    for (double y = 5; y < size.height; y += 10) {
      for (double x = 5; x < size.width; x += 10) {
        canvas.drawCircle(Offset(x, y), 0.7, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
