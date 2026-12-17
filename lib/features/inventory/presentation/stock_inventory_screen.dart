import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../domain/stock_movement.dart';
import 'stock_ledger_screen.dart';

class StockInventoryScreen extends StatefulWidget {
  const StockInventoryScreen({super.key});

  @override
  State<StockInventoryScreen> createState() => _StockInventoryScreenState();
}

class _StockInventoryScreenState extends State<StockInventoryScreen> {
  static const _green = Color(0xFF0F5B43);
  static const _ink = Color(0xFF17212B);
  static const _muted = Color(0xFF56636D);
  static const _border = Color(0xFFE0E4E1);
  static const _filters = ['All', 'Milk', 'Products', 'Cream & Loni'];

  final _adjustmentQuantityController = TextEditingController();
  final List<_InventoryItem> _items = [
    _InventoryItem(
      name: 'Paneer',
      description: 'Finished • Min 20 kg',
      quantity: 18.5,
      unit: 'kg',
      type: _InventoryType.product,
      ledgerType: 'Finished Good',
      opening: 10,
      made: 18,
      sold: 8,
      waste: 1.5,
      movements: [
        const StockMovement(
          title: 'Sale #S-108',
          quantity: -6,
          unit: 'kg',
          detail: 'Today, 11:30 AM • Counter Sale',
        ),
        const StockMovement(
          title: 'Production #B-04',
          quantity: 18,
          unit: 'kg',
          detail: 'Today, 10:15 AM • Batch Output',
        ),
        const StockMovement(
          title: 'Spoilage (Approved)',
          quantity: -1.5,
          unit: 'kg',
          detail: 'Yesterday, 6:00 PM • Handling Loss',
        ),
      ],
    ),
    _InventoryItem(
      name: 'Cow Milk',
      description: 'Raw Milk',
      quantity: 45,
      unit: 'L',
      type: _InventoryType.milk,
      ledgerType: 'Raw Milk',
      opening: 0,
      made: 145,
      sold: 100,
      waste: 0,
      movements: [
        const StockMovement(
          title: 'Morning Collection',
          quantity: 145,
          unit: 'L',
          detail: 'Today, 6:45 AM • Milk Collection',
        ),
        const StockMovement(
          title: 'Paneer production',
          quantity: -100,
          unit: 'L',
          detail: 'Today, 10:15 AM • Batch #B-04',
        ),
      ],
      status: 'In Stock',
    ),
    _InventoryItem(
      name: 'Buffalo Milk',
      description: 'Raw Milk',
      quantity: 180,
      unit: 'L',
      type: _InventoryType.milk,
      ledgerType: 'Raw Milk',
      opening: 180,
      made: 0,
      sold: 0,
      waste: 0,
      movements: [
        const StockMovement(
          title: 'Opening tank',
          quantity: 180,
          unit: 'L',
          detail: 'Today, 5:00 AM • Tank Balance',
        ),
      ],
    ),
    _InventoryItem(
      name: 'Dahi',
      description: 'Finished Product',
      quantity: 48,
      unit: 'kg',
      type: _InventoryType.product,
      ledgerType: 'Finished Good',
      opening: 0,
      made: 48,
      sold: 0,
      waste: 0,
      movements: [
        const StockMovement(
          title: 'Production batch',
          quantity: 48,
          unit: 'kg',
          detail: 'Today, 7:30 AM • Batch Output',
        ),
      ],
    ),
    _InventoryItem(
      name: 'Cream',
      description: 'Intermediate',
      quantity: 14,
      unit: 'kg',
      type: _InventoryType.intermediate,
      ledgerType: 'Intermediate',
      opening: 14,
      made: 0,
      sold: 0,
      waste: 0,
      movements: [
        const StockMovement(
          title: 'Previous balance',
          quantity: 14,
          unit: 'kg',
          detail: 'Today • Opening Stock',
        ),
      ],
    ),
    _InventoryItem(
      name: 'Loni',
      description: 'Intermediate',
      quantity: 9.5,
      unit: 'kg',
      type: _InventoryType.intermediate,
      ledgerType: 'Intermediate',
      opening: 0,
      made: 9.5,
      sold: 0,
      waste: 0,
      movements: [
        const StockMovement(
          title: 'Churning',
          quantity: 9.5,
          unit: 'kg',
          detail: 'Today • Production Output',
        ),
      ],
    ),
    _InventoryItem(
      name: 'Ghee',
      description: 'Finished Product',
      quantity: 26,
      unit: 'kg',
      type: _InventoryType.product,
      ledgerType: 'Finished Good',
      opening: 0,
      made: 26,
      sold: 0,
      waste: 0,
      movements: [
        const StockMovement(
          title: 'Previous production',
          quantity: 26,
          unit: 'kg',
          detail: 'Today • Production Output',
        ),
      ],
    ),
  ];

  String _selectedFilter = 'All';
  bool _pendingReview = true;

  @override
  void dispose() {
    _adjustmentQuantityController.dispose();
    super.dispose();
  }

  List<_InventoryItem> get _visibleItems {
    return _items.where((item) {
      return switch (_selectedFilter) {
        'Milk' => item.type == _InventoryType.milk,
        'Products' => item.type == _InventoryType.product,
        'Cream & Loni' => item.type == _InventoryType.intermediate,
        _ => true,
      };
    }).toList();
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

  Future<void> _openAdjustment() async {
    _adjustmentQuantityController.clear();
    var selectedItem = _items.first.name;
    var isAdding = true;
    var errorMessage = '';

    final adjustment = await showDialog<_StockAdjustment>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Adjust Stock'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  key: const ValueKey('adjustmentItemDropdown'),
                  initialValue: selectedItem,
                  decoration: const InputDecoration(
                    labelText: 'Inventory item',
                  ),
                  items: [
                    for (final item in _items)
                      DropdownMenuItem(
                        value: item.name,
                        child: Text(item.name),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => selectedItem = value);
                    }
                  },
                ),
                const SizedBox(height: 10),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('Add')),
                    ButtonSegment(value: false, label: Text('Remove')),
                  ],
                  selected: {isAdding},
                  onSelectionChanged: (values) {
                    setDialogState(() => isAdding = values.first);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const ValueKey('adjustmentQuantityInput'),
                  controller: _adjustmentQuantityController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Quantity (${_itemByName(selectedItem).unit})',
                  ),
                ),
                if (errorMessage.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    errorMessage,
                    style: const TextStyle(
                      color: Color(0xFFB3261E),
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final quantity = double.tryParse(
                  _adjustmentQuantityController.text,
                );
                if (quantity == null || quantity <= 0) {
                  setDialogState(
                    () => errorMessage = 'Enter a quantity greater than zero.',
                  );
                  return;
                }
                final item = _itemByName(selectedItem);
                if (!isAdding && quantity > item.quantity) {
                  setDialogState(
                    () => errorMessage =
                        'Cannot remove more than ${item.quantity} ${item.unit}.',
                  );
                  return;
                }
                Navigator.pop(
                  context,
                  _StockAdjustment(
                    itemName: selectedItem,
                    quantity: quantity,
                    isAdding: isAdding,
                  ),
                );
              },
              child: const Text('Save Adjustment'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || adjustment == null) return;
    final item = _itemByName(adjustment.itemName);
    final signedQuantity = adjustment.isAdding
        ? adjustment.quantity
        : -adjustment.quantity;
    setState(() {
      item.quantity += signedQuantity;
      item.movements.insert(
        0,
        StockMovement(
          title: 'Manual Adjustment',
          quantity: signedQuantity,
          unit: item.unit,
          detail: 'Today • Manual stock correction',
        ),
      );
    });
    _showMessage('${item.name} stock adjusted.');
  }

  Future<void> _openLedger(_InventoryItem item) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => StockLedgerScreen(
          itemName: item.name,
          itemType: item.ledgerType,
          quantity: item.quantity,
          unit: item.unit,
          opening: item.opening,
          made: item.made,
          sold: item.sold,
          waste: item.waste,
          movements: List.unmodifiable(item.movements),
          onMovementSubmitted: (result) {
            if (!mounted) return;
            setState(() {
              item.movements.insert(0, result.movement);
              if (result.appliesImmediately) {
                item.quantity += result.movement.quantity;
              }
            });
          },
        ),
      ),
    );
  }

  Future<void> _reviewPending() async {
    final reviewed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pending Stock Review'),
        content: const Text(
          'Paneer has a 1.5 kg variance against the minimum stock level. Review the stock ledger before marking this alert complete.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep Pending'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Mark Reviewed'),
          ),
        ],
      ),
    );
    if (!mounted || reviewed != true) return;
    setState(() => _pendingReview = false);
    _showMessage('Stock alert marked reviewed for this session.');
  }

  _InventoryItem _itemByName(String name) =>
      _items.firstWhere((item) => item.name == name);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      body: SafeArea(
        child: CustomPaint(
          painter: _InventoryDotPainter(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final panelWidth = math.min(constraints.maxWidth - 58, 440.0);
              final panelHeight = math.min(constraints.maxHeight - 44, 760.0);
              return Padding(
                padding: const EdgeInsets.fromLTRB(6, 12, 6, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(
                      height: 20,
                      child: Padding(
                        padding: EdgeInsets.only(left: 30),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '16 · Stock Inventory',
                            style: TextStyle(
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
        border: Border.all(color: const Color(0xFFD7DDDA)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          _buildHeader(),
          _buildFilters(),
          if (_pendingReview) _buildPendingBanner(),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
              itemCount: _visibleItems.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) =>
                  _buildInventoryCard(_visibleItems[index]),
            ),
          ),
          const SizedBox(
            height: 42,
            child: Center(
              child: Text(
                'Tap any item to view stock ledger & movements',
                style: TextStyle(color: _muted, fontSize: 9),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 53,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(7, 0, 10, 0),
        child: Row(
          children: [
            IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back, size: 18),
              color: _ink,
              tooltip: 'Back',
              visualDensity: VisualDensity.compact,
            ),
            const SizedBox(width: 4),
            const Expanded(
              child: Text(
                'Stock Inventory',
                style: TextStyle(
                  color: _ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(
              height: 32,
              child: ElevatedButton.icon(
                key: const ValueKey('adjustStockButton'),
                onPressed: _openAdjustment,
                icon: const Icon(Icons.add, size: 12),
                label: const Text(
                  'Adjust',
                  style: TextStyle(fontSize: 8, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB9EFD8),
                  foregroundColor: _green,
                  elevation: 0,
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

  Widget _buildFilters() {
    return SizedBox(
      height: 49,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(11, 8, 11, 6),
        itemCount: _filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final selected = filter == _selectedFilter;
          return OutlinedButton(
            key: ValueKey('inventoryFilter$filter'),
            onPressed: () => setState(() => _selectedFilter = filter),
            style: OutlinedButton.styleFrom(
              backgroundColor: selected ? _green : Colors.white,
              foregroundColor: selected ? Colors.white : _ink,
              side: BorderSide(color: selected ? _green : _border),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: const StadiumBorder(),
            ),
            child: Text(
              filter,
              style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w600),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPendingBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(11, 2, 11, 0),
      child: Material(
        color: const Color(0xFFFFDDDA),
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          key: const ValueKey('pendingStockReview'),
          onTap: _reviewPending,
          borderRadius: BorderRadius.circular(9),
          child: SizedBox(
            height: 34,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Color(0xFFB3261E),
                    size: 12,
                  ),
                  const SizedBox(width: 5),
                  const Expanded(
                    child: Text(
                      '1 Pending • Paneer −1.5 kg',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Color(0xFF9D201B),
                        fontSize: 8,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Text(
                    'Review >',
                    style: TextStyle(
                      color: Color(0xFF9D201B),
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInventoryCard(_InventoryItem item) {
    final isLow = item.name == 'Paneer' && item.quantity < 20;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        key: ValueKey('inventoryItem${item.name}'),
        onTap: () => _openLedger(item),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: const BoxConstraints(minHeight: 62),
          padding: const EdgeInsets.fromLTRB(12, 8, 11, 8),
          decoration: BoxDecoration(
            border: Border.all(color: _border),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.description,
                      style: const TextStyle(color: _muted, fontSize: 8),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${_formatQuantity(item.quantity)} ${item.unit}',
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (isLow || item.status != null) ...[
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isLow
                            ? const Color(0xFFFFDDDA)
                            : const Color(0xFFB9EFD8),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        isLow ? 'Low Stock' : item.status!,
                        style: TextStyle(
                          color: isLow ? const Color(0xFF9D201B) : _green,
                          fontSize: 7,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatQuantity(double value) => value.toStringAsFixed(1);
}

enum _InventoryType { milk, product, intermediate }

class _InventoryItem {
  _InventoryItem({
    required this.name,
    required this.description,
    required this.quantity,
    required this.unit,
    required this.type,
    required this.ledgerType,
    required this.opening,
    required this.made,
    required this.sold,
    required this.waste,
    required this.movements,
    this.status,
  });

  final String name;
  final String description;
  double quantity;
  final String unit;
  final _InventoryType type;
  final String ledgerType;
  final double opening;
  final double made;
  final double sold;
  final double waste;
  final List<StockMovement> movements;
  final String? status;
}

class _StockAdjustment {
  const _StockAdjustment({
    required this.itemName,
    required this.quantity,
    required this.isAdding,
  });

  final String itemName;
  final double quantity;
  final bool isAdding;
}

class _InventoryDotPainter extends CustomPainter {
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
