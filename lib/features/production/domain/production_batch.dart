class ProductionBatch {
  const ProductionBatch({
    required this.category,
    required this.reference,
    required this.time,
    required this.source,
    required this.result,
    required this.milkUsedLiters,
    required this.outputQuantity,
    required this.outputUnit,
    required this.date,
    this.actor = 'Anand',
    this.badge,
    this.badgeKind,
  });

  final String category;
  final String reference;
  final String time;
  final String actor;
  final String source;
  final String result;
  final double milkUsedLiters;
  final double outputQuantity;
  final String outputUnit;
  final DateTime date;
  final String? badge;
  final String? badgeKind;
}

final sampleProductionBatches = <ProductionBatch>[
  ProductionBatch(
    category: 'Paneer',
    reference: 'Batch #B-04',
    time: '10:15 AM',
    source: '100 L Cow Milk',
    result: '18.0 kg Paneer • 2.0 L loss',
    milkUsedLiters: 100,
    outputQuantity: 18,
    outputUnit: 'kg',
    date: DateTime(2026, 5, 14),
    badge: '18% Yield',
    badgeKind: 'yield',
  ),
  ProductionBatch(
    category: 'Ghee',
    reference: 'Batch #B-03',
    time: '09:00 AM',
    source: '11 kg Loni',
    result: '8.2 kg Ghee',
    milkUsedLiters: 0,
    outputQuantity: 8.2,
    outputUnit: 'kg',
    date: DateTime(2026, 5, 14),
    badge: '2.8 kg Loss',
    badgeKind: 'loss',
  ),
  ProductionBatch(
    category: 'Direct Milk Sale',
    reference: 'Entry #D-02',
    time: '08:10 AM',
    source: '185 L Cow Milk',
    result: 'moved to direct retail',
    milkUsedLiters: 185,
    outputQuantity: 0,
    outputUnit: 'L',
    date: DateTime(2026, 5, 14),
    badge: 'Allocated',
    badgeKind: 'allocated',
  ),
  ProductionBatch(
    category: 'Dahi',
    reference: 'Batch #B-01',
    time: '07:30 AM',
    source: '50 L Milk',
    result: '48.0 kg Dahi',
    milkUsedLiters: 50,
    outputQuantity: 48,
    outputUnit: 'kg',
    date: DateTime(2026, 5, 14),
  ),
];
