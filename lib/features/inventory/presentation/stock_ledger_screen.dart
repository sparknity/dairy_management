import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/stock_movement.dart';

class StockLedgerScreen extends StatefulWidget {
  const StockLedgerScreen({
    super.key,
    required this.itemName,
    required this.itemType,
    required this.quantity,
    required this.unit,
    required this.opening,
    required this.made,
    required this.sold,
    required this.waste,
    required this.movements,
    required this.onMovementSubmitted,
  });

  final String itemName;
  final String itemType;
  final double quantity;
  final String unit;
  final double opening;
  final double made;
  final double sold;
  final double waste;
  final List<StockMovement> movements;
  final ValueChanged<StockLedgerResult> onMovementSubmitted;

  @override
  State<StockLedgerScreen> createState() => _StockLedgerScreenState();
}

class _StockLedgerScreenState extends State<StockLedgerScreen> {
  static const _green = Color(0xFF2E6B50);
  static const _ink = Color(0xFF17212B);
  static const _muted = Color(0xFF56636D);
  static const _border = Color(0xFFD8DEDA);
  static const _reasons = ['Spoilage', 'Sample', 'Handling', 'Count Fix'];

  final _quantityController = TextEditingController(text: '1.5');
  late final List<StockMovement> _movements;
  String _selectedReason = 'Spoilage';
  bool _isWastage = true;
  bool _isAdding = false;

  @override
  void initState() {
    super.initState();
    _movements = List.of(widget.movements);
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          content: Text(message),
        ),
      );
  }

  void _submitAdjustment() {
    final amount = double.tryParse(_quantityController.text);
    if (amount == null || amount <= 0) {
      _showMessage('Enter a quantity greater than zero.');
      return;
    }

    final removesStock = _isWastage || !_isAdding;
    if (removesStock && amount > widget.quantity) {
      _showMessage(
        'Cannot remove more than ${_formatQuantity(widget.quantity)} ${widget.unit}.',
      );
      return;
    }

    final now = TimeOfDay.now().format(context);
    final signedAmount = removesStock ? -amount : amount;
    final movement = StockMovement(
      title: _isWastage ? '$_selectedReason (Pending)' : 'Adjustment (Pending)',
      quantity: signedAmount,
      unit: widget.unit,
      detail: 'Today, $now • Requires Owner Approval',
      isPending: true,
    );
    setState(() {
      _movements.insert(0, movement);
      _quantityController.clear();
    });
    widget.onMovementSubmitted(
      StockLedgerResult(movement: movement, appliesImmediately: false),
    );
    _showMessage('Submitted for owner approval; current stock is unchanged.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      body: SafeArea(
        child: CustomPaint(
          painter: _LedgerDotPainter(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final panelWidth = math.min(constraints.maxWidth - 24, 450.0);
              return Column(
                children: [
                  const SizedBox(
                    height: 20,
                    child: Padding(
                      padding: EdgeInsets.only(left: 20),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '17 · Item Ledger & Wastage',
                          style: TextStyle(
                            color: Color(0xFF89939A),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(6, 8, 6, 12),
                      child: Center(
                        child: SizedBox(
                          width: panelWidth,
                          child: _buildContent(),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeader(),
        const SizedBox(height: 10),
        _buildStockSummary(),
        const SizedBox(height: 9),
        _buildAdjustmentCard(),
        const SizedBox(height: 12),
        const Padding(
          padding: EdgeInsets.only(left: 3, bottom: 7),
          child: Text(
            'Movement History',
            style: TextStyle(
              color: _ink,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        _buildMovementHistory(),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 54,
      padding: const EdgeInsets.fromLTRB(6, 0, 8, 0),
      decoration: const BoxDecoration(
        color: Color(0xFFFCFAF9),
        border: Border(bottom: BorderSide(color: Color(0xFFE9E9E8))),
        borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, size: 18),
            color: _ink,
            tooltip: 'Back to stock inventory',
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              '${widget.itemName} Ledger',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _ink,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFB9EFD8),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Text(
              widget.itemType,
              style: const TextStyle(
                color: _green,
                fontSize: 7,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockSummary() {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 11, 10, 9),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          const Text(
            'Current Stock',
            style: TextStyle(color: _ink, fontSize: 8),
          ),
          const SizedBox(height: 2),
          Text(
            '${_formatQuantity(widget.quantity)} ${widget.unit}',
            style: const TextStyle(
              color: _ink,
              fontSize: 23,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(height: 1, color: Color(0xFFE9EBE8)),
          ),
          Row(
            children: [
              _summaryMetric('Open', widget.opening, isPositive: null),
              _summaryMetric('Made', widget.made, isPositive: true),
              _summaryMetric('Sold', widget.sold, isPositive: false),
              _summaryMetric('Waste', widget.waste, isPositive: false),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryMetric(
    String label,
    double quantity, {
    required bool? isPositive,
  }) {
    final value = isPositive == null
        ? _formatQuantity(quantity)
        : '${isPositive ? '+' : '-'}${_formatQuantity(quantity)}';
    final color = isPositive == true
        ? _green
        : isPositive == false
        ? const Color(0xFFB3261E)
        : _ink;
    return Expanded(
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: _muted, fontSize: 7)),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdjustmentCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 11, 11, 11),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Log Wastage or Adjustment',
            style: TextStyle(
              color: _ink,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 38,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: const Color(0xFFF0EEED),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                _modeButton(
                  label: 'Wastage (-)',
                  selected: _isWastage,
                  onTap: () => setState(() => _isWastage = true),
                ),
                _modeButton(
                  label: 'Adjust (+/-)',
                  selected: !_isWastage,
                  onTap: () => setState(() => _isWastage = false),
                ),
              ],
            ),
          ),
          if (!_isWastage) ...[
            const SizedBox(height: 7),
            Row(
              children: [
                _directionButton(
                  'Add Stock',
                  selected: _isAdding,
                  isAdding: true,
                ),
                const SizedBox(width: 6),
                _directionButton(
                  'Remove Stock',
                  selected: !_isAdding,
                  isAdding: false,
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('ledgerQuantityInput'),
            controller: _quantityController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
            style: const TextStyle(
              color: _ink,
              fontSize: 23,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              suffixText: widget.unit,
              suffixStyle: const TextStyle(
                color: _muted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              filled: true,
              fillColor: const Color(0xFFF8F7F6),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 6,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: _border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: _border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: _green),
              ),
            ),
          ),
          const SizedBox(height: 7),
          Wrap(
            spacing: 5,
            runSpacing: 4,
            children: [
              for (final reason in _reasons)
                _reasonChip(
                  reason,
                  selected: _selectedReason == reason,
                  onTap: () => setState(() => _selectedReason = reason),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: 25,
            padding: const EdgeInsets.symmetric(horizontal: 9),
            decoration: BoxDecoration(
              color: const Color(0xFFDCE8FF),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  color: Color(0xFF1E5AA6),
                  size: 12,
                ),
                SizedBox(width: 5),
                Text(
                  'Requires Owner approval',
                  style: TextStyle(
                    color: Color(0xFF1E5AA6),
                    fontSize: 8,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 36,
            child: OutlinedButton(
              onPressed: _submitAdjustment,
              style: OutlinedButton.styleFrom(
                foregroundColor: _green,
                side: const BorderSide(color: _green),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              child: const Text(
                'Submit Adjustment',
                style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? _green : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : _ink,
              fontSize: 8,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _directionButton(
    String label, {
    required bool selected,
    required bool isAdding,
  }) {
    return Expanded(
      child: OutlinedButton(
        onPressed: () => setState(() => _isAdding = isAdding),
        style: OutlinedButton.styleFrom(
          foregroundColor: selected ? Colors.white : _ink,
          backgroundColor: selected ? _green : Colors.white,
          side: BorderSide(color: selected ? _green : _border),
          padding: EdgeInsets.zero,
          minimumSize: const Size(0, 30),
          shape: const StadiumBorder(),
        ),
        child: Text(label, style: const TextStyle(fontSize: 8)),
      ),
    );
  }

  Widget _reasonChip(
    String label, {
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? const Color(0xFFB9EFD8) : const Color(0xFFF5F4F2),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? const Color(0xFF58AE88) : _border,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? _green : _ink,
              fontSize: 8,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMovementHistory() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          for (var index = 0; index < _movements.length; index++) ...[
            _movementTile(_movements[index]),
            if (index != _movements.length - 1)
              const Divider(height: 1, color: Color(0xFFF0F1EF)),
          ],
        ],
      ),
    );
  }

  Widget _movementTile(StockMovement movement) {
    final isLoss = movement.quantity < 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(11, 9, 11, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movement.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: movement.isPending ? const Color(0xFF9D201B) : _ink,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  movement.detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _muted, fontSize: 8),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${isLoss ? '-' : '+'}${_formatQuantity(movement.quantity.abs())} ${movement.unit}',
            style: TextStyle(
              color: isLoss ? const Color(0xFFB3261E) : const Color(0xFF16724E),
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  String _formatQuantity(double value) => value.toStringAsFixed(1);
}

class _LedgerDotPainter extends CustomPainter {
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
