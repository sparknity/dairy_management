import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class ReportsAnalyticsScreen extends StatefulWidget {
  const ReportsAnalyticsScreen({super.key});

  @override
  State<ReportsAnalyticsScreen> createState() => _ReportsAnalyticsScreenState();
}

class _ReportsAnalyticsScreenState extends State<ReportsAnalyticsScreen> {
  static const _green = Color(0xFF2E6B50);
  static const _ink = Color(0xFF17212B);
  static const _border = Color(0xFFDCE1DE);
  static const _reportNames = [
    'Collection',
    'Milk Balance',
    'Production',
    'Stock Ledger',
    'Farmer Khata',
    'Customer Due',
    'Audit Log',
  ];
  static const _trend = [
    _TrendValue(date: '06 Dec', label: '580 L', value: 580),
    _TrendValue(date: '07 Dec', label: '615 L', value: 615),
    _TrendValue(date: '08 Dec', label: '595 L', value: 595),
    _TrendValue(date: '09 Dec', label: '640 L', value: 640),
    _TrendValue(date: '10 Dec', label: '690 L', value: 690),
  ];

  DateTime _startDate = DateTime(2026, 12, 1);
  DateTime _endDate = DateTime(2026, 12, 10);
  String _selectedReport = 'Collection';

  String get _cycleLabel {
    final startDay = _startDate.day.toString().padLeft(2, '0');
    final endDay = _endDate.day.toString().padLeft(2, '0');
    final range =
        _startDate.month == _endDate.month && _startDate.year == _endDate.year
        ? '$startDay–$endDay ${_monthName(_endDate.month)} ${_endDate.year}'
        : '$startDay ${_monthName(_startDate.month)} – '
              '$endDay ${_monthName(_endDate.month)} ${_endDate.year}';
    final cycleDays = _endDate.difference(_startDate).inDays + 1;
    return '$range ($cycleDays-Day Cycle)';
  }

  Future<void> _changeDateRange() async {
    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
      helpText: 'Select report cycle',
      saveText: 'Apply',
    );
    if (!mounted || selected == null) return;
    setState(() {
      _startDate = selected.start;
      _endDate = selected.end;
    });
  }

  Future<void> _exportReport() async {
    final format = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export Report'),
        content: Text(
          'Export $_selectedReport for $_cycleLabel. '
          'Copy a spreadsheet-compatible CSV summary, or preview the PDF.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(context, 'pdf'),
            child: const Text('PDF Preview'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, 'csv'),
            child: const Text('Copy CSV'),
          ),
        ],
      ),
    );
    if (!mounted || format == null) return;

    final content = _reportCsv;
    if (format == 'csv') {
      await Clipboard.setData(ClipboardData(text: content));
      if (mounted) _showMessage('CSV report copied for Excel.');
    } else {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('PDF Preview'),
          content: SingleChildScrollView(child: SelectableText(content)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }
  }

  String get _reportCsv => [
    'Report,$_selectedReport',
    'Cycle,$_cycleLabel',
    'Milk Collected,6240 L',
    'Made Today & Cycle,680 kg',
    'Farmer Paid,192000',
    'Customer Due,14320',
    'Payment Mode,Amount',
    'UPI,112000',
    'Cash,72000',
    'Bank,8000',
  ].join('\n');

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      body: SafeArea(
        child: CustomPaint(
          painter: _ReportsDotPainter(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final panelWidth = math.min(constraints.maxWidth - 40, 440.0);
              final panelHeight = math.min(constraints.maxHeight - 64, 900.0);
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(
                      height: 20,
                      child: Padding(
                        padding: EdgeInsets.only(left: 8),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '25 · Reports & Analytics',
                            style: TextStyle(
                              color: Color(0xFFA8AFAC),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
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
          const Divider(height: 1, color: Color(0xFFE8EBE8)),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(11, 10, 11, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSummaryGrid(),
                  const SizedBox(height: 11),
                  _buildTrendCard(),
                  const SizedBox(height: 11),
                  _buildPaymentSummary(),
                  const SizedBox(height: 11),
                  _buildDownloads(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 59,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(5, 5, 8, 5),
        child: Row(
          children: [
            IconButton(
              key: const ValueKey('reportsBack'),
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back, size: 15),
              color: _ink,
              tooltip: 'Back',
              visualDensity: VisualDensity.compact,
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Reports',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    _cycleLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: _ink, fontSize: 7),
                  ),
                ],
              ),
            ),
            OutlinedButton.icon(
              key: const ValueKey('changeReportDate'),
              onPressed: _changeDateRange,
              icon: const Icon(Icons.calendar_today_outlined, size: 10),
              label: const Text('Change', style: TextStyle(fontSize: 7)),
              style: OutlinedButton.styleFrom(
                foregroundColor: _ink,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 29),
                side: const BorderSide(color: _border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryGrid() {
    return GridView.count(
      key: const ValueKey('reportSummaryGrid'),
      crossAxisCount: 2,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 1.9,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: const [
        _ReportMetric(label: 'Milk Collected', value: '6,240 L'),
        _ReportMetric(label: 'Made Today & Cycle', value: '680 kg'),
        _ReportMetric(label: 'Farmer Paid', value: '₹ 1,92,000'),
        _ReportMetric(
          label: 'Customer Due',
          value: '₹ 14,320',
          valueColor: Color(0xFFCC2020),
        ),
      ],
    );
  }

  Widget _buildTrendCard() {
    return _card(
      padding: const EdgeInsets.fromLTRB(11, 9, 11, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Milk & Production Trend',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0EFED),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Last 5 Days',
                  style: TextStyle(color: _ink, fontSize: 6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          SizedBox(
            height: 94,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var index = 0; index < _trend.length; index++)
                  Expanded(
                    child: _TrendBar(
                      item: _trend[index],
                      highlighted: index == _trend.length - 1,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSummary() {
    return _card(
      padding: const EdgeInsets.fromLTRB(11, 10, 11, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Payment Mode Summary',
            style: TextStyle(
              color: _ink,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          const _PaymentModeRow(
            color: Color(0xFF2E6B50),
            name: 'UPI',
            amount: '₹ 1,12,000',
          ),
          const Divider(height: 1, color: Color(0xFFE9E9E7)),
          const _PaymentModeRow(
            color: Color(0xFF0875C9),
            name: 'Cash',
            amount: '₹ 72,000',
          ),
          const Divider(height: 1, color: Color(0xFFE9E9E7)),
          const _PaymentModeRow(
            color: Color(0xFF7C8580),
            name: 'Bank',
            amount: '₹ 8,000',
          ),
        ],
      ),
    );
  }

  Widget _buildDownloads() {
    return _card(
      padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Download / Share Reports',
            style: TextStyle(
              color: _ink,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: [
              for (final report in _reportNames)
                _ReportChip(
                  key: ValueKey('reportChip$report'),
                  label: report,
                  selected: report == _selectedReport,
                  onTap: () => setState(() => _selectedReport = report),
                ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 37,
            child: ElevatedButton.icon(
              key: const ValueKey('exportReport'),
              onPressed: _exportReport,
              icon: const Icon(Icons.download_outlined, size: 12),
              label: const Text(
                'Export PDF / Excel',
                style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _green,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child, required EdgeInsetsGeometry padding}) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: child,
    );
  }
}

class _ReportMetric extends StatelessWidget {
  const _ReportMetric({
    required this.label,
    required this.value,
    this.valueColor = _ReportsAnalyticsScreenState._ink,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 7, 7),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _ReportsAnalyticsScreenState._border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: _ReportsAnalyticsScreenState._ink,
              fontSize: 7,
            ),
          ),
          Text(
            value,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: valueColor,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendValue {
  const _TrendValue({
    required this.date,
    required this.label,
    required this.value,
  });

  final String date;
  final String label;
  final double value;
}

class _TrendBar extends StatelessWidget {
  const _TrendBar({required this.item, required this.highlighted});

  final _TrendValue item;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final height = 55 * item.value / 700;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        children: [
          Text(
            item.label,
            style: const TextStyle(
              color: _ReportsAnalyticsScreenState._ink,
              fontSize: 6,
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: double.infinity,
                height: height,
                decoration: BoxDecoration(
                  color: highlighted
                      ? _ReportsAnalyticsScreenState._green
                      : const Color(0xFFE8E6E6),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.date,
            style: TextStyle(
              color: highlighted
                  ? _ReportsAnalyticsScreenState._green
                  : _ReportsAnalyticsScreenState._ink,
              fontSize: 6,
              fontWeight: highlighted ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentModeRow extends StatelessWidget {
  const _PaymentModeRow({
    required this.color,
    required this.name,
    required this.amount,
  });

  final Color color;
  final String name;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 29,
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                color: _ReportsAnalyticsScreenState._ink,
                fontSize: 8,
              ),
            ),
          ),
          Text(
            amount,
            style: const TextStyle(
              color: _ReportsAnalyticsScreenState._ink,
              fontSize: 8,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportChip extends StatelessWidget {
  const _ReportChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? _ReportsAnalyticsScreenState._green
              : const Color(0xFFF0EFED),
          border: Border.all(
            color: selected
                ? _ReportsAnalyticsScreenState._green
                : _ReportsAnalyticsScreenState._border,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : _ReportsAnalyticsScreenState._ink,
            fontSize: 7,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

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

class _ReportsDotPainter extends CustomPainter {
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
