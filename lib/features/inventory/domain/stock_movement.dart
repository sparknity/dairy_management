class StockMovement {
  const StockMovement({
    required this.title,
    required this.quantity,
    required this.unit,
    required this.detail,
    this.isPending = false,
  });

  final String title;
  final double quantity;
  final String unit;
  final String detail;
  final bool isPending;
}

class StockLedgerResult {
  const StockLedgerResult({
    required this.movement,
    required this.appliesImmediately,
  });

  final StockMovement movement;
  final bool appliesImmediately;
}
