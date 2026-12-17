import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../domain/production_batch.dart';

class ProductionBatchHistoryScreen extends StatefulWidget {
  const ProductionBatchHistoryScreen({super.key, required this.batches});

  final List<ProductionBatch> batches;

  @override
  State<ProductionBatchHistoryScreen> createState() =>
      _ProductionBatchHistoryScreenState();
}

class _ProductionBatchHistoryScreenState
    extends State<ProductionBatchHistoryScreen> {
  static const _purple = Color(0xFF6655FF);
  static const _green = Color(0xFF0F5B43);
  static const _ink = Color(0xFF17212B);
  static const _muted = Color(0xFF51606A);
  static const _border = Color(0xFFD8DEDA);
  static const _filters = ['All', 'Dahi', 'Paneer', 'Ghee', 'Direct Sale'];

  late DateTime _selectedDate;
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.batches.isEmpty
        ? DateUtils.dateOnly(DateTime.now())
        : widget.batches
              .map((batch) => batch.date)
              .reduce((latest, date) => date.isAfter(latest) ? date : latest);
  }

  List<ProductionBatch> get _visibleBatches {
    final selectedDay = DateUtils.dateOnly(_selectedDate);
    return widget.batches.where((batch) {
      final matchesDate = DateUtils.isSameDay(batch.date, selectedDay);
      final matchesFilter = switch (_selectedFilter) {
        'Direct Sale' => batch.category == 'Direct Milk Sale',
        'All' => true,
        _ => batch.category == _selectedFilter,
      };
      return matchesDate && matchesFilter;
    }).toList();
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (date == null || !mounted) return;
    setState(() {
      _selectedDate = date;
      _selectedFilter = 'All';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      body: SafeArea(
        child: CustomPaint(
          painter: _BatchHistoryDotPainter(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final panelWidth = math.min(constraints.maxWidth - 48, 440.0);
              final panelHeight = math.min(constraints.maxHeight - 64, 720.0);
              return Padding(
                padding: const EdgeInsets.fromLTRB(6, 18, 6, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(
                      height: 20,
                      child: Padding(
                        padding: EdgeInsets.only(left: 12),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '15 · Production Batch History',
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
    final batches = _visibleBatches;
    final milkUsed = batches.fold<double>(
      0,
      (total, batch) => total + batch.milkUsedLiters,
    );
    final output = batches.fold<double>(
      0,
      (total, batch) => total + batch.outputQuantity,
    );

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFCFAF9),
        border: Border.all(color: _purple, width: 4),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        children: [
          _buildHeader(),
          const Divider(height: 1, color: Color(0xFFE9E9E8)),
          _buildFilters(),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Container(
              height: 37,
              padding: const EdgeInsets.symmetric(horizontal: 11),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: _border),
                borderRadius: BorderRadius.circular(9),
              ),
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  '${batches.length} ${batches.length == 1 ? 'Entry' : 'Entries'}  •  ${_formatQuantity(milkUsed)} L Used  •  ${_formatQuantity(output)} kg Made',
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: batches.isEmpty
                ? const Center(
                    child: Text(
                      'No production entries for this date.',
                      style: TextStyle(color: _muted, fontSize: 10),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                    itemCount: batches.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 9),
                    itemBuilder: (context, index) =>
                        _buildBatchCard(batches[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(7, 0, 10, 0),
        child: Row(
          children: [
            IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back, size: 18),
              color: _ink,
              tooltip: 'Back to production',
              visualDensity: VisualDensity.compact,
            ),
            const SizedBox(width: 4),
            const Expanded(
              child: Text(
                'Production Batches',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(
              height: 29,
              child: OutlinedButton.icon(
                key: const ValueKey('batchHistoryDateButton'),
                onPressed: _selectDate,
                icon: const Icon(Icons.calendar_today_outlined, size: 10),
                label: Text(
                  '${_selectedDate.day} ${_monthName(_selectedDate.month)}',
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _ink,
                  side: const BorderSide(color: _border),
                  padding: const EdgeInsets.symmetric(horizontal: 9),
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
      height: 50,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 9, 12, 4),
        itemCount: _filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final selected = filter == _selectedFilter;
          return OutlinedButton(
            key: ValueKey('batchFilter$filter'),
            onPressed: () => setState(() => _selectedFilter = filter),
            style: OutlinedButton.styleFrom(
              backgroundColor: selected ? _green : Colors.white,
              foregroundColor: selected ? Colors.white : _ink,
              side: BorderSide(color: selected ? _green : _border),
              padding: const EdgeInsets.symmetric(horizontal: 13),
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

  Widget _buildBatchCard(ProductionBatch batch) {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  batch.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (batch.badge != null) _buildBadge(batch),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${batch.reference} • ${batch.time} • By ${batch.actor}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: _muted, fontSize: 8),
          ),
          const SizedBox(height: 7),
          Text(
            '${batch.source} → ${batch.result}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: _ink,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(ProductionBatch batch) {
    final (background, foreground) = switch (batch.badgeKind) {
      'yield' => (const Color(0xFFE0E1DE), const Color(0xFF3C464D)),
      'loss' => (const Color(0xFFFFDEDC), const Color(0xFF9C2420)),
      'allocated' => (const Color(0xFFDCE8FF), const Color(0xFF173B75)),
      _ => (const Color(0xFFECEDEB), _muted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        batch.badge!,
        style: TextStyle(
          color: foreground,
          fontSize: 7,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _formatQuantity(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);

  String _monthName(int month) => const [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ][month - 1];
}

class _BatchHistoryDotPainter extends CustomPainter {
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
