import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class DailyClosingScreen extends StatefulWidget {
  const DailyClosingScreen({super.key});

  @override
  State<DailyClosingScreen> createState() => _DailyClosingScreenState();
}

class _DailyClosingScreenState extends State<DailyClosingScreen> {
  static const _green = Color(0xFF2E6B50);
  static const _ink = Color(0xFF17212B);
  static const _muted = Color(0xFF59656E);
  static const _border = Color(0xFFDCE1DE);
  static const _date = '11 Dec 2026';
  static const _bookCowMilk = 20.0;
  static const _bookBuffaloMilk = 15.0;

  final _cowController = TextEditingController(text: '19.2');
  final _buffaloController = TextEditingController(text: '15.0');
  final _closingNoteController = TextEditingController(
    text: 'Tank evaporation & testing loss',
  );
  final _wastageAmountController = TextEditingController();
  final _wastageReasonController = TextEditingController();
  double _loggedWastage = 0;
  bool _varianceLogged = false;

  double get _cowPhysical => double.tryParse(_cowController.text.trim()) ?? 0;
  double get _buffaloPhysical =>
      double.tryParse(_buffaloController.text.trim()) ?? 0;
  double get _cowDifference => _cowPhysical - _bookCowMilk;
  double get _buffaloDifference => _buffaloPhysical - _bookBuffaloMilk;
  double get _totalDifference =>
      _cowDifference.abs() + _buffaloDifference.abs();

  @override
  void initState() {
    super.initState();
    _cowController.addListener(_handlePhysicalMilkChanged);
    _buffaloController.addListener(_handlePhysicalMilkChanged);
  }

  @override
  void dispose() {
    _cowController
      ..removeListener(_handlePhysicalMilkChanged)
      ..dispose();
    _buffaloController
      ..removeListener(_handlePhysicalMilkChanged)
      ..dispose();
    _closingNoteController.dispose();
    _wastageAmountController.dispose();
    _wastageReasonController.dispose();
    super.dispose();
  }

  void _handlePhysicalMilkChanged() {
    setState(() {
      _varianceLogged = false;
      _loggedWastage = 0;
    });
  }

  Future<void> _fileWastageAdjustment() async {
    _wastageAmountController.text = _formatQuantity(_totalDifference);
    _wastageReasonController.text = _closingNoteController.text.trim();
    String? errorMessage;
    final amount = await showDialog<double>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          scrollable: true,
          title: const Text('File Wastage Adjustment'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const ValueKey('wastageAdjustmentAmount'),
                controller: _wastageAmountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                decoration: InputDecoration(
                  labelText: 'Wastage quantity (L)',
                  suffixText: 'L',
                  errorText: errorMessage,
                ),
              ),
              TextField(
                key: const ValueKey('wastageAdjustmentReason'),
                controller: _wastageReasonController,
                decoration: const InputDecoration(labelText: 'Reason'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final value = double.tryParse(_wastageAmountController.text);
                if (value == null ||
                    value <= 0 ||
                    _wastageReasonController.text.trim().isEmpty) {
                  setDialogState(
                    () => errorMessage =
                        'Enter a positive quantity and a reason.',
                  );
                  return;
                }
                Navigator.pop(dialogContext, value);
              },
              child: const Text('Save Adjustment'),
            ),
          ],
        ),
      ),
    );
    final reason = _wastageReasonController.text.trim();
    if (!mounted || amount == null) return;

    setState(() {
      _loggedWastage = amount;
      _varianceLogged = true;
      _closingNoteController.text = reason;
    });
  }

  Future<void> _approveAndLock() async {
    if (_totalDifference > 0 &&
        !_varianceLogged &&
        _closingNoteController.text.trim().isEmpty) {
      _showMessage(
        'Add a closing note or file the wastage adjustment before locking.',
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Approve & Lock Day?'),
        content: Text(
          'This will close the dairy day for $_date. '
          'The closing balance is 35.0 L.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Review'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Approve & Lock'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    Navigator.of(context).pop(true);
  }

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
        child: LayoutBuilder(
          builder: (context, constraints) {
            final panelWidth = math.min(constraints.maxWidth - 24, 440.0);
            final panelHeight = math.min(constraints.maxHeight - 84, 740.0);
            return CustomPaint(
              painter: _DailyClosingDotPainter(),
              child: SizedBox.expand(
                child: Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Column(
                    children: [
                      const SizedBox(
                        height: 20,
                        child: Padding(
                          padding: EdgeInsets.only(left: 14),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '24 · Daily Closing — Physical Milk Check',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPanel() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFCFAF9),
        border: Border.all(color: const Color(0xFFD7DDDA)),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        children: [
          _buildHeader(),
          const Divider(height: 1, color: Color(0xFFE8EBE8)),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(7, 6, 7, 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildMilkSummary(),
                  const SizedBox(height: 6),
                  _buildPhysicalMilkCheck(),
                  const SizedBox(height: 6),
                  _buildVarianceNote(),
                  const SizedBox(height: 5),
                  _buildClosingNote(),
                  if (_totalDifference > 0) ...[
                    const SizedBox(height: 3),
                    InkWell(
                      key: const ValueKey('fileWastageAdjustment'),
                      onTap: _fileWastageAdjustment,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          '+ File Wastage Adjustment',
                          style: TextStyle(
                            color: _green,
                            fontSize: 6,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(7, 5, 7, 6),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFFE8EBE8))),
            ),
            child: SizedBox(
              height: 26,
              width: double.infinity,
              child: ElevatedButton.icon(
                key: const ValueKey('approveDailyClosing'),
                onPressed: _approveAndLock,
                icon: const Icon(Icons.lock_outline, size: 8),
                label: const Text(
                  'Approve & Lock Day (11 Dec)',
                  style: TextStyle(fontSize: 6, fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _green,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 32,
      child: Row(
        children: [
          IconButton(
            key: const ValueKey('dailyClosingBack'),
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, size: 12),
            color: _ink,
            tooltip: 'Back',
            visualDensity: VisualDensity.compact,
          ),
          const Expanded(
            child: Text(
              'Daily Closing',
              style: TextStyle(
                color: _ink,
                fontSize: 7,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 6),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFD8F2E6),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Text(
              _date,
              style: TextStyle(
                color: _green,
                fontSize: 5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMilkSummary() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Total Milk In',
                      style: TextStyle(color: _muted, fontSize: 5),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '642.5 L',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFD8F2E6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Book Closing: 35.0 L',
                  style: TextStyle(
                    color: _green,
                    fontSize: 5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Wrap(
            spacing: 4,
            runSpacing: 3,
            children: [
              const _SummaryChip(label: 'Direct Sale', value: '185 L'),
              const _SummaryChip(label: 'Production', value: '420 L'),
              _SummaryChip(
                label: 'Wastage',
                value: '${_formatQuantity(2.5 + _loggedWastage)} L',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPhysicalMilkCheck() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Physical Milk Check',
            style: TextStyle(
              color: _ink,
              fontSize: 7,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          _buildMilkRow(
            label: 'Cow Milk',
            book: _bookCowMilk,
            controller: _cowController,
            key: const ValueKey('cowPhysicalMilk'),
            difference: _cowDifference,
          ),
          const SizedBox(height: 4),
          _buildMilkRow(
            label: 'Buffalo Milk',
            book: _bookBuffaloMilk,
            controller: _buffaloController,
            key: const ValueKey('buffaloPhysicalMilk'),
            difference: _buffaloDifference,
          ),
        ],
      ),
    );
  }

  Widget _buildMilkRow({
    required String label,
    required double book,
    required TextEditingController controller,
    required Key key,
    required double difference,
  }) {
    final matched = difference.abs() < 0.05;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Book: ${_formatQuantity(book)} L',
                style: const TextStyle(color: _muted, fontSize: 5),
              ),
            ],
          ),
        ),
        SizedBox(
          width: 61,
          height: 24,
          child: TextField(
            key: key,
            controller: controller,
            textAlign: TextAlign.center,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
            style: const TextStyle(
              color: _ink,
              fontSize: 7,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              suffixText: 'L',
              suffixStyle: const TextStyle(color: _muted, fontSize: 5),
              filled: true,
              fillColor: const Color(0xFFF5F4F2),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 4,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: const BorderSide(color: _border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: const BorderSide(color: _border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: const BorderSide(color: _green),
              ),
            ),
          ),
        ),
        const SizedBox(width: 5),
        SizedBox(
          width: 42,
          child: Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
              decoration: BoxDecoration(
                color: matched
                    ? const Color(0xFFD8F2E6)
                    : const Color(0xFFFFDDDA),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                matched ? 'Matched' : '${_formatSigned(difference)} L Diff',
                style: TextStyle(
                  color: matched ? _green : const Color(0xFFB3261E),
                  fontSize: 5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVarianceNote() {
    if (_totalDifference <= 0) {
      return Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: const Color(0xFFD8F2E6),
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Text(
          'Physical milk matches the book closing balance.',
          style: TextStyle(color: _green, fontSize: 5),
        ),
      );
    }
    final difference = _formatQuantity(_totalDifference);
    final species = [
      if (_cowDifference.abs() >= 0.05) 'Cow Milk',
      if (_buffaloDifference.abs() >= 0.05) 'Buffalo Milk',
    ].join(' and ');
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: _varianceLogged
            ? const Color(0xFFD8F2E6)
            : const Color(0xFFFFF1F0),
        border: Border.all(
          color: _varianceLogged
              ? const Color(0xFFB8DFCC)
              : const Color(0xFFF1C7C4),
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            _varianceLogged ? Icons.check_circle_outline : Icons.warning_amber,
            color: _varianceLogged ? _green : const Color(0xFFB3261E),
            size: 8,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              _varianceLogged
                  ? '$difference L $species difference logged as wastage.'
                  : '$difference L $species difference found. Log wastage or add Owner note to lock day.',
              style: TextStyle(
                color: _varianceLogged ? _green : const Color(0xFF8F2925),
                fontSize: 5,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClosingNote() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Reason / Closing Note',
          style: TextStyle(color: _ink, fontSize: 5),
        ),
        const SizedBox(height: 3),
        SizedBox(
          height: 25,
          child: TextField(
            key: const ValueKey('dailyClosingNote'),
            controller: _closingNoteController,
            style: const TextStyle(color: _ink, fontSize: 6),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF5F4F2),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 7,
                vertical: 5,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: const BorderSide(color: _border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: const BorderSide(color: _border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: const BorderSide(color: _green),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(7),
      ),
      child: child,
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFF0EFED),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label $value',
        style: const TextStyle(
          color: _DailyClosingScreenState._muted,
          fontSize: 5,
        ),
      ),
    );
  }
}

String _formatSigned(double amount) {
  final sign = amount < 0 ? '−' : '+';
  return '$sign${_formatQuantity(amount.abs())}';
}

String _formatQuantity(double amount) {
  return amount.toStringAsFixed(1);
}

class _DailyClosingDotPainter extends CustomPainter {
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
