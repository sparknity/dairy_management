import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/dairy_home_dashboard_screen.dart';

class OpeningStockDuesScreen extends StatefulWidget {
  const OpeningStockDuesScreen({
    super.key,
    this.dairyName = 'Shree Ganesh Dairy',
  });

  final String dairyName;

  @override
  State<OpeningStockDuesScreen> createState() => _OpeningStockDuesScreenState();
}

class _OpeningStockDuesScreenState extends State<OpeningStockDuesScreen> {
  static const _green = Color(0xFF2E6B50);
  static const _ink = Color(0xFF202326);
  static const _muted = Color(0xFF596169);
  static const _border = Color(0xFFD8DDDA);

  final _formKey = GlobalKey<FormState>();
  final _editFormKey = GlobalKey<FormState>();
  final _cowMilkController = TextEditingController(text: '120.0');
  final _buffaloMilkController = TextEditingController(text: '95.0');
  final _paneerController = TextEditingController(text: '10.0');
  final _gheeController = TextEditingController(text: '18.0');
  final _farmerPayablesController = TextEditingController(text: '12400');
  final _customerDuesController = TextEditingController(text: '5800');
  final _editAmountController = TextEditingController();

  bool _ownerSignOff = true;

  @override
  void dispose() {
    _cowMilkController.dispose();
    _buffaloMilkController.dispose();
    _paneerController.dispose();
    _gheeController.dispose();
    _farmerPayablesController.dispose();
    _customerDuesController.dispose();
    _editAmountController.dispose();
    super.dispose();
  }

  String? _validateQuantity(String? value) {
    final quantity = double.tryParse(value ?? '');
    if (quantity == null || quantity < 0) return 'Enter a valid quantity';
    return null;
  }

  String? _validateAmount(String? value) {
    final amount = int.tryParse(value ?? '');
    if (amount == null || amount < 0) return 'Enter a valid amount';
    return null;
  }

  Future<void> _editAmount({required bool farmers}) async {
    final controller = farmers
        ? _farmerPayablesController
        : _customerDuesController;
    _editAmountController.text = controller.text;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(farmers ? 'Edit Farmer Payables' : 'Edit Customer Dues'),
        content: Form(
          key: _editFormKey,
          child: TextFormField(
            controller: _editAmountController,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: _validateAmount,
            decoration: const InputDecoration(
              labelText: 'Opening balance (₹)',
              prefixText: '₹ ',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (_editFormKey.currentState!.validate()) {
                Navigator.pop(context, true);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (!mounted || saved != true) return;
    setState(() {
      controller.text = _editAmountController.text;
    });
  }

  void _saveBaseline() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (!_ownerSignOff) {
      _showMessage(
        'Confirm Owner Go-Live Sign-Off before saving the baseline.',
      );
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => DairyHomeDashboardScreen(dairyName: widget.dairyName),
      ),
      (route) => false,
    );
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
          painter: _OpeningStockDotPainter(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 15, 20),
            child: Column(
              children: [
                const SizedBox(
                  height: 20,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '05 · Opening Stock & Dues (Go-Live)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Color(0xFFADB4B1),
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
                      color: const Color(0xFFFCFAF9),
                      border: Border.all(color: _border),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Column(
                      children: [
                        _buildHeader(),
                        Expanded(
                          child: Form(
                            key: _formKey,
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(
                                11,
                                10,
                                11,
                                10,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildInformationNote(),
                                  const SizedBox(height: 10),
                                  _buildStockCard(),
                                  const SizedBox(height: 10),
                                  _buildDuesCard(),
                                  const SizedBox(height: 10),
                                  _buildOwnerSignOff(),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.fromLTRB(11, 8, 11, 9),
                          decoration: const BoxDecoration(
                            border: Border(
                              top: BorderSide(color: Color(0xFFE6E8E6)),
                            ),
                          ),
                          child: SizedBox(
                            height: 38,
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _saveBaseline,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _green,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text(
                                'Save Baseline & Open Home',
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

  Widget _buildHeader() {
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, size: 18),
            visualDensity: VisualDensity.compact,
            color: _ink,
            tooltip: 'Back to dairy setup',
          ),
          const SizedBox(width: 2),
          const Expanded(
            child: Text(
              'Opening Stock & Dues',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _ink,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 10),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFE3EDFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Go-Live Setup',
              style: TextStyle(
                color: Color(0xFF2856A6),
                fontSize: 7,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInformationNote() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F5F3),
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline, size: 16, color: _green),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Enter quantities and balances from your register before starting Day 1.',
              style: TextStyle(color: _muted, fontSize: 9, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockCard() {
    return _SectionCard(
      title: 'Opening Stock Today',
      children: [
        _StockRow(
          label: 'Cow Milk',
          unit: 'L',
          controller: _cowMilkController,
          validator: _validateQuantity,
        ),
        _StockRow(
          label: 'Buffalo Milk',
          unit: 'L',
          controller: _buffaloMilkController,
          validator: _validateQuantity,
        ),
        _StockRow(
          label: 'Paneer',
          unit: 'kg',
          controller: _paneerController,
          validator: _validateQuantity,
        ),
        _StockRow(
          label: 'Ghee',
          unit: 'kg',
          controller: _gheeController,
          validator: _validateQuantity,
        ),
      ],
    );
  }

  Widget _buildDuesCard() {
    return _SectionCard(
      title: 'Opening Khata Balances',
      children: [
        _DuesRow(
          label: 'Farmer Payables',
          detail: '(14 Farmers)',
          amount: _formatCurrency(_farmerPayablesController.text),
          onEdit: () => _editAmount(farmers: true),
        ),
        _DuesRow(
          label: 'Customer Dues',
          detail: '(6 Accounts)',
          amount: _formatCurrency(_customerDuesController.text),
          onEdit: () => _editAmount(farmers: false),
        ),
      ],
    );
  }

  Widget _buildOwnerSignOff() {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 8, 8, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Owner Go-Live Sign-Off',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Locks opening baseline for accurate audit',
                  style: TextStyle(color: _muted, fontSize: 8),
                ),
              ],
            ),
          ),
          Switch(
            value: _ownerSignOff,
            onChanged: (value) => setState(() => _ownerSignOff = value),
            activeTrackColor: _green,
            activeThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFD7DDDA),
            inactiveThumbColor: Colors.white,
          ),
        ],
      ),
    );
  }

  String _formatCurrency(String amount) {
    final digits = int.tryParse(amount);
    if (digits == null) return '₹ $amount';
    final value = digits.toString();
    if (value.length <= 3) return '₹ $value';
    final lastThree = value.substring(value.length - 3);
    var leading = value.substring(0, value.length - 3);
    var groupedLeading = '';
    while (leading.length > 2) {
      groupedLeading =
          ',${leading.substring(leading.length - 2)}$groupedLeading';
      leading = leading.substring(0, leading.length - 2);
    }
    return '₹ $leading$groupedLeading,$lastThree';
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _OpeningStockDuesScreenState._border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(11, 9, 11, 8),
            child: Text(
              title,
              style: const TextStyle(
                color: _OpeningStockDuesScreenState._ink,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE6E8E6)),
          for (var index = 0; index < children.length; index++) ...[
            children[index],
            if (index != children.length - 1)
              const Divider(height: 1, color: Color(0xFFE6E8E6)),
          ],
        ],
      ),
    );
  }
}

class _StockRow extends StatelessWidget {
  const _StockRow({
    required this.label,
    required this.unit,
    required this.controller,
    required this.validator,
  });

  final String label;
  final String unit;
  final TextEditingController controller;
  final String? Function(String?) validator;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 49,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: _OpeningStockDuesScreenState._ink,
                  fontSize: 10,
                ),
              ),
            ),
            SizedBox(
              width: 86,
              child: TextFormField(
                controller: controller,
                validator: validator,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _OpeningStockDuesScreenState._ink,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  suffixText: unit,
                  suffixStyle: const TextStyle(
                    color: _OpeningStockDuesScreenState._muted,
                    fontSize: 8,
                  ),
                  isDense: true,
                  filled: true,
                  fillColor: const Color(0xFFF5F4F2),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 9,
                  ),
                  border: OutlineInputBorder(
                    borderSide: const BorderSide(
                      color: _OpeningStockDuesScreenState._border,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                      color: _OpeningStockDuesScreenState._border,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(
                      color: _OpeningStockDuesScreenState._green,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  errorStyle: const TextStyle(fontSize: 7, height: 0.9),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DuesRow extends StatelessWidget {
  const _DuesRow({
    required this.label,
    required this.detail,
    required this.amount,
    required this.onEdit,
  });

  final String label;
  final String detail;
  final String amount;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11),
        child: Row(
          children: [
            Expanded(
              child: RichText(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  style: const TextStyle(
                    color: _OpeningStockDuesScreenState._ink,
                    fontSize: 10,
                  ),
                  children: [
                    TextSpan(text: '$label '),
                    TextSpan(
                      text: detail,
                      style: const TextStyle(
                        color: _OpeningStockDuesScreenState._muted,
                        fontSize: 8,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  amount,
                  style: const TextStyle(
                    color: _OpeningStockDuesScreenState._ink,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                GestureDetector(
                  onTap: onEdit,
                  child: const Text(
                    'Edit / CSV',
                    style: TextStyle(
                      color: Color(0xFF286344),
                      fontSize: 8,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OpeningStockDotPainter extends CustomPainter {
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
