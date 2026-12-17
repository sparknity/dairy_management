import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class CustomerFormData {
  const CustomerFormData({
    required this.name,
    required this.mobile,
    required this.customerType,
    required this.openingBalanceDue,
    required this.isActive,
  });

  final String name;
  final String mobile;
  final String customerType;
  final double openingBalanceDue;
  final bool isActive;
}

class CustomerFormScreen extends StatefulWidget {
  const CustomerFormScreen({super.key, this.initialData});

  final CustomerFormData? initialData;

  @override
  State<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends State<CustomerFormScreen> {
  static const _green = Color(0xFF2E6B50);
  static const _ink = Color(0xFF17212B);
  static const _muted = Color(0xFF59656E);
  static const _border = Color(0xFFDCE1DE);
  static const _fieldFill = Color(0xFFF7F6F4);
  static const _customerTypes = ['Retail', 'Sweet Shop', 'Hotel / Bulk'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _mobileController;
  late final TextEditingController _balanceController;
  late String _customerType;
  late bool _isActive;

  bool get _isEditing => widget.initialData != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialData;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _mobileController = TextEditingController(text: initial?.mobile ?? '');
    _balanceController = TextEditingController(
      text: _formatCurrency(initial?.openingBalanceDue ?? 0),
    );
    _customerType = initial?.customerType ?? 'Retail';
    _isActive = initial?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      CustomerFormData(
        name: _nameController.text.trim(),
        mobile: _mobileController.text.trim(),
        customerType: _customerType,
        openingBalanceDue: double.parse(
          _balanceController.text.replaceAll(',', ''),
        ),
        isActive: _isActive,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final panelWidth = math.min(constraints.maxWidth - 48, 440.0);
            final panelHeight = math.min(constraints.maxHeight - 100, 740.0);
            return CustomPaint(
              painter: _CustomerFormDotPainter(),
              child: SizedBox.expand(
                child: Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Column(
                    children: [
                      const SizedBox(
                        height: 20,
                        child: Padding(
                          padding: EdgeInsets.only(left: 14),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '20 · Add / Edit Customer',
                              style: TextStyle(
                                color: Color(0xFFA8AFAC),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 38),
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
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 40,
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back, size: 16),
                  color: _ink,
                  tooltip: 'Back',
                  visualDensity: VisualDensity.compact,
                ),
                Text(
                  _isEditing ? 'Edit Customer' : 'Add Customer',
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE8EBE8)),
          Expanded(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 7),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildDetailsCard(),
                    const SizedBox(height: 7),
                    _buildOpeningBalanceCard(),
                    const SizedBox(height: 7),
                    _buildActiveCard(),
                  ],
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(8, 5, 8, 6),
            decoration: const BoxDecoration(
              color: Color(0xFFFCFAF9),
              border: Border(top: BorderSide(color: Color(0xFFE8EBE8))),
            ),
            child: SizedBox(
              height: 27,
              width: double.infinity,
              child: ElevatedButton(
                key: const ValueKey('saveCustomer'),
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _green,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: Text(
                  _isEditing ? 'Save Changes' : 'Save Customer',
                  style: const TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Customer Details',
            style: TextStyle(
              color: _ink,
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          _buildTextField(
            label: 'Full Name',
            key: const ValueKey('customerNameInput'),
            controller: _nameController,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter customer name' : null,
          ),
          const SizedBox(height: 6),
          _buildTextField(
            label: 'Mobile Number',
            key: const ValueKey('customerMobileInput'),
            controller: _mobileController,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
            ],
            validator: (value) {
              final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
              return digits.length < 10 ? 'Enter a valid mobile number' : null;
            },
          ),
          const SizedBox(height: 7),
          const Text(
            'Customer Type',
            style: TextStyle(color: _ink, fontSize: 7),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              for (final type in _customerTypes) ...[
                Expanded(child: _typeButton(type)),
                if (type != _customerTypes.last) const SizedBox(width: 4),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOpeningBalanceCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Opening Khata at Go-Live',
            style: TextStyle(
              color: _ink,
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Opening Balance Due',
            style: TextStyle(color: _ink, fontSize: 7),
          ),
          const SizedBox(height: 3),
          TextFormField(
            key: const ValueKey('customerOpeningBalanceInput'),
            controller: _balanceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[\d,.]')),
            ],
            validator: (value) {
              final amount = double.tryParse((value ?? '').replaceAll(',', ''));
              return amount == null || amount < 0
                  ? 'Enter a valid balance'
                  : null;
            },
            style: const TextStyle(
              color: _ink,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              prefixText: '₹ ',
              filled: true,
              fillColor: _fieldFill,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 8,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: _border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: _border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: _green),
              ),
              errorStyle: const TextStyle(fontSize: 7),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Enter any unpaid balance carried forward before Day 1',
            style: TextStyle(color: _muted, fontSize: 7, height: 1.25),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveCard() {
    return _card(
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Active Customer',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Allows customer credit ledger & payment tracking',
                  style: TextStyle(color: _muted, fontSize: 7),
                ),
              ],
            ),
          ),
          Switch(
            key: const ValueKey('customerActiveSwitch'),
            value: _isActive,
            onChanged: (value) => setState(() => _isActive = value),
            activeTrackColor: _green,
            activeThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFD5DAD7),
            inactiveThumbColor: Colors.white,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required Key key,
    required TextEditingController controller,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: const TextStyle(color: _ink, fontSize: 7)),
        const SizedBox(height: 3),
        TextFormField(
          key: key,
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          style: const TextStyle(color: _ink, fontSize: 8),
          decoration: InputDecoration(
            filled: true,
            fillColor: _fieldFill,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 7,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: _border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: _border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: _green),
            ),
            errorStyle: const TextStyle(fontSize: 6),
          ),
        ),
      ],
    );
  }

  Widget _typeButton(String type) {
    final selected = _customerType == type;
    return SizedBox(
      height: 24,
      child: OutlinedButton(
        key: ValueKey('customerType$type'),
        onPressed: () => setState(() => _customerType = type),
        style: OutlinedButton.styleFrom(
          backgroundColor: selected ? _green : const Color(0xFFFCFAF9),
          foregroundColor: selected ? Colors.white : _ink,
          padding: const EdgeInsets.symmetric(horizontal: 2),
          side: BorderSide(color: selected ? _green : _border),
          shape: const StadiumBorder(),
        ),
        child: Text(
          type,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 6, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: child,
    );
  }
}

String _formatCurrency(double amount) {
  final digits = amount.round().toString();
  if (digits.length <= 3) return digits;
  final lastThree = digits.substring(digits.length - 3);
  var leading = digits.substring(0, digits.length - 3);
  var groups = '';
  while (leading.length > 2) {
    groups = ',${leading.substring(leading.length - 2)}$groups';
    leading = leading.substring(0, leading.length - 2);
  }
  return '$leading$groups,$lastThree';
}

class _CustomerFormDotPainter extends CustomPainter {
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
