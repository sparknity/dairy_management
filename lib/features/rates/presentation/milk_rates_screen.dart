import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class MilkRatesScreen extends StatefulWidget {
  const MilkRatesScreen({super.key, this.initialRates});

  final Map<String, double>? initialRates;

  @override
  State<MilkRatesScreen> createState() => _MilkRatesScreenState();
}

class _MilkRatesScreenState extends State<MilkRatesScreen> {
  static const _green = Color(0xFF0F5B43);
  static const _ink = Color(0xFF17212B);
  static const _muted = Color(0xFF59656E);
  static const _border = Color(0xFFDCE1DE);
  static const _outline = Color(0xFF6457F5);
  static const _rateNames = [
    'Cow Milk',
    'Buffalo Milk',
    'Dahi',
    'Paneer',
    'Loni',
    'Ghee',
  ];

  late final Map<String, TextEditingController> _rateControllers;
  final _editRateController = TextEditingController();
  final _fatSnfController = TextEditingController();
  bool _fatSnfEnabled = true;
  Map<String, double>? _savedRates;

  @override
  void initState() {
    super.initState();
    _fatSnfEnabled =
        widget.initialRates == null ||
        widget.initialRates!.containsKey('FAT 6.5 / SNF 9.0');
    _fatSnfRow1Rate =
        widget.initialRates?['FAT 6.5 / SNF 9.0'] ?? _fatSnfRow1Rate;
    _fatSnfRow2Rate =
        widget.initialRates?['FAT 6.8 / SNF 9.0'] ?? _fatSnfRow2Rate;
    final rates = {
      'Cow Milk': 38.00,
      'Buffalo Milk': 58.40,
      'Dahi': 100.0,
      'Paneer': 360.0,
      'Loni': 480.0,
      'Ghee': 650.0,
      ...?widget.initialRates,
    };
    _rateControllers = {
      for (final name in _rateNames)
        name: TextEditingController(text: _formatRate(rates[name]!)),
    };
  }

  @override
  void dispose() {
    for (final controller in _rateControllers.values) {
      controller.dispose();
    }
    _editRateController.dispose();
    _fatSnfController.dispose();
    super.dispose();
  }

  Future<void> _editRate(String name) async {
    final controller = _rateControllers[name]!;
    _editRateController.text = controller.text;
    String? errorText;
    final rate = await showDialog<double>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Edit $name rate'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: ValueKey('editRateInput$name'),
                controller: _editRateController,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                onChanged: (_) => setDialogState(() => errorText = null),
                decoration: InputDecoration(
                  labelText: name == 'Cow Milk' || name == 'Buffalo Milk'
                      ? 'Purchase rate per L'
                      : 'Selling rate per kg',
                  prefixText: '₹ ',
                ),
              ),
              if (errorText != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    errorText!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final value = double.tryParse(_editRateController.text);
                if (value == null || value < 0) {
                  setDialogState(
                    () => errorText = 'Enter a valid non-negative rate.',
                  );
                  return;
                }
                Navigator.pop(context, value);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || rate == null) return;
    setState(() {
      controller.text = _formatRate(rate);
      _savedRates = null;
    });
  }

  Future<void> _editFatSnfRate(int index) async {
    final original = index == 0 ? _fatSnfRow1Rate : _fatSnfRow2Rate;
    _fatSnfController.text = _formatRate(original);
    String? errorText;
    final rate = await showDialog<double>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit FAT / SNF Rate'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: ValueKey('editFatSnfRate$index'),
                controller: _fatSnfController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                onChanged: (_) => setDialogState(() => errorText = null),
                decoration: const InputDecoration(
                  labelText: 'Rate per litre',
                  prefixText: '₹ ',
                ),
              ),
              if (errorText != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    errorText!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final value = double.tryParse(_fatSnfController.text);
                if (value == null || value < 0) {
                  setDialogState(
                    () => errorText = 'Enter a valid non-negative rate.',
                  );
                  return;
                }
                Navigator.pop(context, value);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || rate == null) return;
    setState(() {
      if (index == 0) {
        _fatSnfRow1Rate = rate;
      } else {
        _fatSnfRow2Rate = rate;
      }
      _savedRates = null;
    });
  }

  double _fatSnfRow1Rate = 59.50;
  double _fatSnfRow2Rate = 61.20;

  Future<void> _editRateGrid() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('FAT / SNF Rate Grid'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _gridEditButton(
              key: const ValueKey('editFatSnfGridRow1'),
              label: 'FAT 6.5 / SNF 9.0',
              rate: _fatSnfRow1Rate,
              onTap: () async {
                Navigator.pop(context);
                await _editFatSnfRate(0);
                if (mounted) await _editRateGrid();
              },
            ),
            _gridEditButton(
              key: const ValueKey('editFatSnfGridRow2'),
              label: 'FAT 6.8 / SNF 9.0',
              rate: _fatSnfRow2Rate,
              onTap: () async {
                Navigator.pop(context);
                await _editFatSnfRate(1);
                if (mounted) await _editRateGrid();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Widget _gridEditButton({
    required Key key,
    required String label,
    required double rate,
    required VoidCallback onTap,
  }) {
    return TextButton(
      key: key,
      onPressed: onTap,
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text('₹ ${_formatRate(rate)}'),
        ],
      ),
    );
  }

  void _saveEffectiveRates() {
    final rates = <String, double>{};
    for (final name in _rateNames) {
      final rate = double.tryParse(_rateControllers[name]!.text);
      if (rate == null || rate < 0) {
        _showMessage('Enter valid non-negative rates before saving.');
        return;
      }
      rates[name] = rate;
    }
    if (_fatSnfEnabled) {
      rates['FAT 6.5 / SNF 9.0'] = _fatSnfRow1Rate;
      rates['FAT 6.8 / SNF 9.0'] = _fatSnfRow2Rate;
    }
    setState(() => _savedRates = rates);
    _showMessage('Effective rates saved from 12 Dec for this session.');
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
        child: CustomPaint(
          painter: _MilkRatesDotPainter(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final panelWidth = math.min(constraints.maxWidth - 40, 440.0);
              final panelHeight = math.min(constraints.maxHeight - 48, 900.0);
              return Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(
                      height: 22,
                      child: Padding(
                        padding: EdgeInsets.only(left: 4),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '28 · Milk Rates & FAT/SNF Chart',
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
                    const SizedBox(height: 4),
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
        border: Border.all(color: _outline, width: 4),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(10, 4, 10, 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildForwardNotice(),
                  const SizedBox(height: 11),
                  _buildRateCard(
                    title: 'Raw Milk Purchase Rates',
                    rates: const ['Cow Milk', 'Buffalo Milk'],
                    unit: '/ L',
                  ),
                  const SizedBox(height: 11),
                  _buildRateCard(
                    title: 'Finished Product Rates',
                    rates: const ['Dahi', 'Paneer', 'Loni', 'Ghee'],
                    unit: '/ kg',
                  ),
                  const SizedBox(height: 11),
                  _buildFatSnfCard(),
                  if (_savedRates != null) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'Effective rates are saved for this session.',
                      key: ValueKey('ratesSavedStatus'),
                      style: TextStyle(
                        color: _green,
                        fontSize: 8,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 5, 10, 9),
            child: SizedBox(
              height: 39,
              width: double.infinity,
              child: ElevatedButton(
                key: const ValueKey('saveEffectiveRates'),
                onPressed: _saveEffectiveRates,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _green,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                child: const Text(
                  'Save Effective Rates',
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700),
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
      height: 54,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(7, 4, 10, 4),
        child: Row(
          children: [
            IconButton(
              key: const ValueKey('milkRatesBack'),
              onPressed: () => Navigator.of(context).pop(_savedRates),
              icon: const Icon(Icons.arrow_back, size: 16),
              color: _ink,
              tooltip: 'Back',
              visualDensity: VisualDensity.compact,
            ),
            const Expanded(
              child: Text(
                'Milk Rates & Chart',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFDCE9FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'From 12 Dec',
                style: TextStyle(
                  color: Color(0xFF2457A6),
                  fontSize: 7,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForwardNotice() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFE9EFFD),
        border: Border.all(color: const Color(0xFFD2DFFF)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: Color(0xFF2457A6), size: 12),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Rate updates apply forward only — past entries keep original frozen rate',
              style: TextStyle(
                color: Color(0xFF2457A6),
                fontSize: 8,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRateCard({
    required String title,
    required List<String> rates,
    required String unit,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(11, 10, 11, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          for (var index = 0; index < rates.length; index++) ...[
            _buildRateRow(rates[index], unit),
            if (index != rates.length - 1)
              const Divider(
                height: 1,
                thickness: 0.6,
                indent: 11,
                endIndent: 11,
                color: Color(0xFFE7E9E7),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildRateRow(String name, String unit) {
    final amount = _rateControllers[name]!.text;
    return InkWell(
      key: ValueKey('milkRateRow$name'),
      onTap: () => _editRate(name),
      child: SizedBox(
        height: 42,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(color: _ink, fontSize: 9),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F4F1),
                  border: Border.all(color: _border),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '₹  $amount $unit',
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFatSnfCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 39,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(11, 0, 7, 0),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Optional FAT / SNF Rate Chart',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Switch(
                    key: const ValueKey('fatSnfRateChartToggle'),
                    value: _fatSnfEnabled,
                    onChanged: (value) => setState(() {
                      _fatSnfEnabled = value;
                      _savedRates = null;
                    }),
                    activeTrackColor: _green,
                    activeThumbColor: Colors.white,
                    inactiveTrackColor: const Color(0xFFD5DAD7),
                    inactiveThumbColor: Colors.white,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ],
              ),
            ),
          ),
          if (_fatSnfEnabled) ...[
            const Divider(
              height: 1,
              thickness: 0.6,
              indent: 11,
              endIndent: 11,
              color: Color(0xFFE7E9E7),
            ),
            _buildFatSnfRow('FAT 6.5 / SNF 9.0', _fatSnfRow1Rate, 0),
            const Divider(
              height: 1,
              thickness: 0.6,
              indent: 11,
              endIndent: 11,
              color: Color(0xFFE7E9E7),
            ),
            _buildFatSnfRow('FAT 6.8 / SNF 9.0', _fatSnfRow2Rate, 1),
            const Divider(
              height: 1,
              thickness: 0.6,
              indent: 11,
              endIndent: 11,
              color: Color(0xFFE7E9E7),
            ),
            InkWell(
              key: const ValueKey('editFatSnfRateGrid'),
              onTap: _editRateGrid,
              child: const SizedBox(
                height: 35,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 11),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Edit Rate Grid',
                          style: TextStyle(
                            color: _green,
                            fontSize: 8,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(Icons.chevron_right, color: _green, size: 13),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFatSnfRow(String label, double rate, int index) {
    return InkWell(
      key: ValueKey('fatSnfRateRow$index'),
      onTap: () => _editFatSnfRate(index),
      child: SizedBox(
        height: 29,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(color: _muted, fontSize: 8),
                ),
              ),
              Text(
                '₹ ${_formatRate(rate)}',
                style: const TextStyle(
                  color: _ink,
                  fontSize: 8,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _formatRate(double rate) {
  return rate == rate.roundToDouble()
      ? rate.toStringAsFixed(0)
      : rate.toStringAsFixed(2);
}

class _MilkRatesDotPainter extends CustomPainter {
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
