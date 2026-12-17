import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/dairy_home_dashboard_screen.dart';
import 'opening_stock_dues_screen.dart';

class DairySetupScreen extends StatefulWidget {
  const DairySetupScreen({super.key});

  @override
  State<DairySetupScreen> createState() => _DairySetupScreenState();
}

class _DairySetupScreenState extends State<DairySetupScreen> {
  static const _green = Color(0xFF2E6B50);
  static const _ink = Color(0xFF25282B);
  static const _muted = Color(0xFF596169);
  static const _border = Color(0xFFD8DDDA);
  static const _panel = Color(0xFFFCFAF9);
  static const _blue = Color(0xFF4167C8);

  final _formKey = GlobalKey<FormState>();
  final _dairyNameController = TextEditingController(
    text: 'Shree Ganesh Dairy',
  );
  final _locationController = TextEditingController(text: 'Baramati, Pune');
  final _rates = <_RateInput>[
    _RateInput(label: 'Cow Milk Buy', amount: '38.00', unit: '/ L'),
    _RateInput(label: 'Buffalo Milk Buy', amount: '58.00', unit: '/ L'),
    _RateInput(label: 'Paneer Sell', amount: '380', unit: '/ kg'),
    _RateInput(label: 'Ghee Sell', amount: '650', unit: '/ kg'),
  ];

  final _handledProducts = <String, bool>{
    'Cow Milk': true,
    'Buffalo Milk': true,
    'Dahi': true,
    'Paneer': true,
    'Cream & Loni': true,
    'Ghee': true,
  };

  @override
  void dispose() {
    _dairyNameController.dispose();
    _locationController.dispose();
    for (final rate in _rates) {
      rate.controller.dispose();
    }
    super.dispose();
  }

  void _saveSetup() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (!_handledProducts.values.any((selected) => selected)) {
      _showMessage('Select at least one product or milk type.');
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => DairyHomeDashboardScreen(
          dairyName: _dairyNameController.text.trim(),
        ),
      ),
      (route) => false,
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _openOpeningBalances() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            OpeningStockDuesScreen(dairyName: _dairyNameController.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      body: SafeArea(
        child: CustomPaint(
          painter: _SetupDotPainter(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(5, 7, 5, 4),
            child: Column(
              children: [
                const SizedBox(
                  height: 20,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '04 · Dairy Setup & Base Rates',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Color(0xFF929A97),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: _panel,
                      border: Border.all(color: _border),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Column(
                      children: [
                        _buildTopBar(),
                        Expanded(
                          child: Form(
                            key: _formKey,
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildDairyDetails(),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'What Do You Handle?',
                                    style: TextStyle(
                                      color: _ink,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 9),
                                  _buildProductOptions(),
                                  const SizedBox(height: 16),
                                  _buildBaseRates(),
                                  const SizedBox(height: 16),
                                  _buildOpeningBalancesButton(),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 7, 10, 9),
                          child: SizedBox(
                            height: 38,
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _saveSetup,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _green,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text(
                                'Save & Open Home',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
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
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return SizedBox(
      height: 54,
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, size: 19),
            color: _ink,
            visualDensity: VisualDensity.compact,
            tooltip: 'Back',
          ),
          const SizedBox(width: 2),
          const Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dairy Setup',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Set up your dairy in under a minute',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: _muted, fontSize: 9),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDairyDetails() {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 10, 11, 11),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Dairy Details',
            style: TextStyle(
              color: _ink,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 9),
          const _SmallLabel('Dairy Name'),
          const SizedBox(height: 4),
          _SetupTextField(
            controller: _dairyNameController,
            validator: (value) => _required(value, 'Enter dairy name'),
          ),
          const SizedBox(height: 9),
          const _SmallLabel('City / Village'),
          const SizedBox(height: 4),
          _SetupTextField(
            controller: _locationController,
            validator: (value) => _required(value, 'Enter city or village'),
          ),
        ],
      ),
    );
  }

  Widget _buildProductOptions() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - 8) / 2;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _handledProducts.keys.map((product) {
            final selected = _handledProducts[product]!;
            return SizedBox(
              width: itemWidth,
              height: 39,
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(9),
                child: InkWell(
                  onTap: () => setState(() {
                    _handledProducts[product] = !selected;
                  }),
                  borderRadius: BorderRadius.circular(9),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: selected ? const Color(0xFF9EBCAE) : _border,
                      ),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            product,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _ink,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Container(
                          width: 13,
                          height: 13,
                          decoration: BoxDecoration(
                            color: selected ? _green : Colors.transparent,
                            shape: BoxShape.circle,
                            border: selected
                                ? null
                                : Border.all(color: const Color(0xFF9AA39E)),
                          ),
                          child: selected
                              ? const Icon(
                                  Icons.check,
                                  size: 10,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildBaseRates() {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 10, 11, 4),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Default Base Rates',
            style: TextStyle(
              color: _ink,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          for (var index = 0; index < _rates.length; index++) ...[
            _RateRow(rate: _rates[index], onChanged: () => setState(() {})),
            if (index != _rates.length - 1)
              const Divider(height: 1, color: Color(0xFFE9ECE9)),
          ],
        ],
      ),
    );
  }

  Widget _buildOpeningBalancesButton() {
    return Material(
      color: const Color(0xFFE7EEFF),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: _openOpeningBalances,
        borderRadius: BorderRadius.circular(8),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 11, vertical: 9),
          child: Row(
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                size: 15,
                color: _blue,
              ),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Add Opening Stock & Khata Dues (Go-Live)',
                  style: TextStyle(
                    color: Color(0xFF294986),
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(Icons.chevron_right, size: 17, color: _blue),
            ],
          ),
        ),
      ),
    );
  }

  String? _required(String? value, String message) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }
}

class _RateInput {
  _RateInput({required this.label, required String amount, required this.unit})
    : controller = TextEditingController(text: amount);

  final String label;
  final String unit;
  final TextEditingController controller;
}

class _RateRow extends StatelessWidget {
  const _RateRow({required this.rate, required this.onChanged});

  final _RateInput rate;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 51,
      child: Row(
        children: [
          Expanded(
            child: Text(
              rate.label,
              style: const TextStyle(
                color: _DairySetupScreenState._ink,
                fontSize: 10,
              ),
            ),
          ),
          const SizedBox(width: 7),
          SizedBox(
            width: 88,
            child: TextFormField(
              controller: rate.controller,
              onChanged: (_) => onChanged(),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              validator: (value) {
                final amount = double.tryParse(value ?? '');
                if (amount == null || amount <= 0) return 'Enter rate';
                return null;
              },
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _DairySetupScreenState._ink,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                prefixText: '₹ ',
                prefixStyle: const TextStyle(
                  color: _DairySetupScreenState._muted,
                  fontSize: 9,
                ),
                suffixText: rate.unit,
                suffixStyle: const TextStyle(
                  color: _DairySetupScreenState._muted,
                  fontSize: 8,
                ),
                isDense: true,
                filled: true,
                fillColor: const Color(0xFFF5F4F2),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 3,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: _DairySetupScreenState._border,
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: _DairySetupScreenState._border,
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: _DairySetupScreenState._green,
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                errorStyle: const TextStyle(fontSize: 7, height: 0.9),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallLabel extends StatelessWidget {
  const _SmallLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: _DairySetupScreenState._ink,
        fontSize: 8,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

class _SetupTextField extends StatelessWidget {
  const _SetupTextField({required this.controller, required this.validator});

  final TextEditingController controller;
  final String? Function(String?) validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      style: const TextStyle(color: _DairySetupScreenState._ink, fontSize: 10),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFFF5F4F2),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderSide: const BorderSide(color: _DairySetupScreenState._border),
          borderRadius: BorderRadius.circular(6),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: _DairySetupScreenState._border),
          borderRadius: BorderRadius.circular(6),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: _DairySetupScreenState._green),
          borderRadius: BorderRadius.circular(6),
        ),
        errorStyle: const TextStyle(fontSize: 7, height: 0.9),
      ),
    );
  }
}

class _SetupDotPainter extends CustomPainter {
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
