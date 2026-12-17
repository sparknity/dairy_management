import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class FarmerFormData {
  const FarmerFormData({
    required this.code,
    required this.mobile,
    required this.name,
    required this.village,
    required this.milkType,
    required this.openingBalance,
    required this.balanceType,
    required this.upiId,
    required this.isActive,
  });

  final String code;
  final String mobile;
  final String name;
  final String village;
  final String milkType;
  final double openingBalance;
  final String balanceType;
  final String upiId;
  final bool isActive;
}

class FarmerFormScreen extends StatefulWidget {
  const FarmerFormScreen({
    super.key,
    required this.farmerCode,
    this.initialData,
  });

  final String farmerCode;
  final FarmerFormData? initialData;

  @override
  State<FarmerFormScreen> createState() => _FarmerFormScreenState();
}

class _FarmerFormScreenState extends State<FarmerFormScreen> {
  static const _green = Color(0xFF0F5B43);
  static const _ink = Color(0xFF16212A);
  static const _muted = Color(0xFF52606A);
  static const _border = Color(0xFFD8DEDA);
  static const _fieldFill = Color(0xFFF5F4F2);

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _mobileController;
  late final TextEditingController _nameController;
  late final TextEditingController _villageController;
  late final TextEditingController _balanceController;
  late final TextEditingController _upiController;

  late String _milkType;
  late String _balanceType;
  late bool _isActive;

  bool get _isEditing => widget.initialData != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialData;
    _mobileController = TextEditingController(
      text: initial?.mobile ?? '98221 44509',
    );
    _nameController = TextEditingController(
      text: initial?.name ?? 'Suresh Jadhav',
    );
    _villageController = TextEditingController(
      text: 'Village ${initial?.village ?? 'Khed'}',
    );
    _balanceController = TextEditingController(
      text: _formatAmount(initial?.openingBalance ?? 2400),
    );
    _upiController = TextEditingController(
      text: initial?.upiId ?? 'suresh@upi',
    );
    _milkType = initial?.milkType ?? 'Both';
    _balanceType = initial?.balanceType ?? 'Payable';
    _isActive = initial?.isActive ?? true;
  }

  @override
  void dispose() {
    _mobileController.dispose();
    _nameController.dispose();
    _villageController.dispose();
    _balanceController.dispose();
    _upiController.dispose();
    super.dispose();
  }

  void _saveFarmer() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      FarmerFormData(
        code: widget.initialData?.code ?? widget.farmerCode,
        mobile: _mobileController.text.trim(),
        name: _nameController.text.trim(),
        village: _villageController.text.trim().replaceFirst(
          RegExp(r'^Village\s+', caseSensitive: false),
          '',
        ),
        milkType: _milkType,
        openingBalance: double.parse(
          _balanceController.text.replaceAll(',', ''),
        ),
        balanceType: _balanceType,
        upiId: _upiController.text.trim(),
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
            final panelWidth = math.min(constraints.maxWidth - 24, 440.0);
            final panelHeight = math.min(constraints.maxHeight - 52, 740.0);
            return CustomPaint(
              painter: _FarmerFormDotPainter(),
              child: SizedBox.expand(
                child: Column(
                  children: [
                    SizedBox(
                      height: 20,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 14),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '12 · Add / Edit Farmer',
                            style: const TextStyle(
                              color: Color(0xFFA8AFAC),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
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
            height: 54,
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back, size: 18),
                  color: _ink,
                  tooltip: 'Back',
                ),
                Text(
                  _isEditing ? 'Edit Farmer' : 'Add Farmer',
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 13,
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
                padding: const EdgeInsets.fromLTRB(12, 11, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildIdentityCard(),
                    const SizedBox(height: 11),
                    _buildBalanceCard(),
                    const SizedBox(height: 11),
                    _buildPaymentAndStatusCard(),
                  ],
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            decoration: const BoxDecoration(
              color: Color(0xFFFCFAF9),
              border: Border(top: BorderSide(color: Color(0xFFE8EBE8))),
            ),
            child: SizedBox(
              height: 42,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveFarmer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E6B50),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: Text(
                  _isEditing ? 'Save Changes' : 'Save Farmer',
                  style: const TextStyle(
                    fontSize: 10,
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

  Widget _buildIdentityCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildInput(
                  label: 'Farmer Code',
                  initialText: widget.initialData?.code ?? widget.farmerCode,
                  readOnly: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildInput(
                  label: 'Mobile',
                  controller: _mobileController,
                  key: const ValueKey('farmerMobileInput'),
                  keyboardType: TextInputType.phone,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildInput(
            label: 'Full Name',
            controller: _nameController,
            key: const ValueKey('farmerNameInput'),
            validator: _requiredValidator('Enter farmer name'),
          ),
          const SizedBox(height: 10),
          _buildInput(
            label: 'Village',
            controller: _villageController,
            key: const ValueKey('farmerVillageInput'),
            validator: _requiredValidator('Enter village'),
          ),
          const SizedBox(height: 10),
          const Text('Milk Type', style: TextStyle(color: _ink, fontSize: 8)),
          const SizedBox(height: 5),
          Row(
            children: [
              for (final type in const ['Cow', 'Buffalo', 'Both']) ...[
                Expanded(
                  child: _choiceButton(
                    label: type,
                    selected: _milkType == type,
                    onTap: () => setState(() => _milkType = type),
                  ),
                ),
                if (type != 'Both') const SizedBox(width: 7),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Opening Balance',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFEEEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    _balanceTypeButton('Payable'),
                    _balanceTypeButton('Advance'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          TextFormField(
            key: const ValueKey('openingBalanceInput'),
            controller: _balanceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (value) {
              final amount = double.tryParse((value ?? '').replaceAll(',', ''));
              if (amount == null || amount < 0) {
                return 'Enter a valid opening balance';
              }
              return null;
            },
            style: const TextStyle(
              color: _ink,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              prefixText: '₹ ',
              filled: true,
              fillColor: _fieldFill,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7),
                borderSide: const BorderSide(color: _border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7),
                borderSide: const BorderSide(color: _border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7),
                borderSide: const BorderSide(color: _green),
              ),
              errorStyle: const TextStyle(fontSize: 8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentAndStatusCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildInput(
            label: 'UPI ID (Optional)',
            controller: _upiController,
            key: const ValueKey('farmerUpiInput'),
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Active Farmer',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Keep history when turned off',
                      style: TextStyle(color: _muted, fontSize: 8),
                    ),
                  ],
                ),
              ),
              Switch(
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
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFDCE1DE)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }

  Widget _buildInput({
    required String label,
    Key? key,
    TextEditingController? controller,
    String? initialText,
    TextInputType? keyboardType,
    bool readOnly = false,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: const TextStyle(color: _ink, fontSize: 8)),
        const SizedBox(height: 4),
        TextFormField(
          key: key,
          controller: controller,
          initialValue: controller == null ? initialText : null,
          readOnly: readOnly,
          keyboardType: keyboardType,
          validator: validator,
          style: const TextStyle(color: _ink, fontSize: 10),
          decoration: InputDecoration(
            filled: true,
            fillColor: _fieldFill,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 9,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(7),
              borderSide: const BorderSide(color: _border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(7),
              borderSide: const BorderSide(color: _border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(7),
              borderSide: const BorderSide(color: _green),
            ),
            errorStyle: const TextStyle(fontSize: 7),
          ),
        ),
      ],
    );
  }

  Widget _choiceButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      height: 36,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: selected ? _green : const Color(0xFFF7F7F5),
          foregroundColor: selected ? Colors.white : _ink,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          side: BorderSide(color: selected ? _green : _border),
          shape: const StadiumBorder(),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _balanceTypeButton(String label) {
    final selected = _balanceType == label;
    return InkWell(
      onTap: () => setState(() => _balanceType = label),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? _green : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : _ink,
            fontSize: 8,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  String? Function(String?) _requiredValidator(String message) {
    return (value) => value == null || value.trim().isEmpty ? message : null;
  }

  String _formatAmount(double amount) {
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
}

class _FarmerFormDotPainter extends CustomPainter {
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
