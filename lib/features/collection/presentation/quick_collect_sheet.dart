import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'quality_check_sheet.dart';

class QuickCollectionResult {
  const QuickCollectionResult({
    required this.quantity,
    required this.amount,
    required this.session,
    required this.saveAndNext,
  });

  final double quantity;
  final double amount;
  final String session;
  final bool saveAndNext;
}

class QuickCollectSheet extends StatefulWidget {
  const QuickCollectSheet({
    super.key,
    required this.farmerName,
    required this.animal,
    required this.session,
    required this.rate,
    required this.onQualityScreenChanged,
  });

  final String farmerName;
  final String animal;
  final String session;
  final double rate;
  final ValueChanged<bool> onQualityScreenChanged;

  @override
  State<QuickCollectSheet> createState() => _QuickCollectSheetState();
}

class _QuickCollectSheetState extends State<QuickCollectSheet> {
  static const _green = Color(0xFF2E6B50);
  static const _ink = Color(0xFF202326);
  static const _muted = Color(0xFF596169);
  static const _border = Color(0xFFD8DDDA);

  double _quantity = 12.5;
  double _fat = 0;
  double _snf = 0;
  double _rejected = 0;
  double? _qualityRate;
  bool _qualityOpen = false;

  double get _amount =>
      (_quantity - _rejected).clamp(0.0, _quantity).toDouble() *
      (_qualityRate ?? widget.rate);

  void _setQuantity(double value) {
    setState(() {
      _quantity = double.parse(value.toStringAsFixed(1));
      if (_rejected > _quantity) _rejected = _quantity;
    });
  }

  Future<void> _showQuantityInput() async {
    final controller = TextEditingController(
      text: _quantity.toStringAsFixed(1),
    );
    final formKey = GlobalKey<FormState>();
    final value = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enter Quantity'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,1}')),
            ],
            decoration: const InputDecoration(
              labelText: 'Milk quantity',
              suffixText: 'L',
            ),
            validator: (value) {
              final quantity = double.tryParse(value ?? '');
              if (quantity == null || quantity <= 0) {
                return 'Enter a quantity greater than zero';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, double.parse(controller.text));
              }
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || value == null) return;
    _setQuantity(value);
  }

  Future<void> _showFatSnfReject() async {
    setState(() => _qualityOpen = true);
    widget.onQualityScreenChanged(true);
    QualityCheckResult? result;
    try {
      result = await showModalBottomSheet<QualityCheckResult>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        enableDrag: false,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.transparent,
        builder: (context) {
          final height = MediaQuery.sizeOf(context).height * 0.66;
          return Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(36, 0, 16, 64),
              child: SizedBox(
                height: height.clamp(430.0, 510.0).toDouble(),
                child: QualityCheckSheet(
                  farmerName: widget.farmerName,
                  session: widget.session,
                  acceptedQuantity: _quantity,
                  animal: widget.animal,
                  baseRate: widget.rate,
                ),
              ),
            ),
          );
        },
      );
    } finally {
      if (mounted) {
        setState(() => _qualityOpen = false);
        widget.onQualityScreenChanged(false);
      }
    }

    final savedQuality = result;
    if (!mounted || savedQuality == null) return;
    setState(() {
      _fat = savedQuality.fat;
      _snf = savedQuality.snf;
      _rejected = savedQuality.rejected ? savedQuality.rejectedLiters : 0;
      _qualityRate = savedQuality.autoRate;
    });
    _save(saveAndNext: false);
  }

  void _save({required bool saveAndNext}) {
    Navigator.of(context).pop(
      QuickCollectionResult(
        quantity: _quantity,
        amount: _amount,
        session: widget.session,
        saveAndNext: saveAndNext,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      top: false,
      child: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              color: Color(0xFFFCFAF9),
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(12, 9, 12, 12 + bottomInset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 28,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFBAC6C0),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 13),
                  _buildFarmerHeader(),
                  const SizedBox(height: 8),
                  _buildDeliveryNote(),
                  const SizedBox(height: 11),
                  _buildQuantityStepper(),
                  const SizedBox(height: 11),
                  _buildQuickSelect(),
                  const SizedBox(height: 12),
                  _buildAmountRow(),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 38,
                    child: ElevatedButton(
                      onPressed: () => _save(saveAndNext: false),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _green,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle_outline, size: 14),
                            const SizedBox(width: 6),
                            Text(
                              'Save Collection • ₹ ${_formatCurrency(_amount)}',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 36,
                    child: OutlinedButton(
                      onPressed: () => _save(saveAndNext: true),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _green,
                        side: const BorderSide(color: Color(0xFFB5C4BC)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Save & Next Farmer',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_qualityOpen)
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
                child: const ColoredBox(color: Color(0x66000000)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFarmerHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.farmerName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${widget.animal} Milk • ${widget.session} Shift',
                style: const TextStyle(color: _muted, fontSize: 9),
              ),
            ],
          ),
        ),
        const SizedBox(width: 7),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFFDCE8FF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'Rate: ₹ ${widget.rate.toStringAsFixed(2)}/L',
            style: const TextStyle(
              color: Color(0xFF193E79),
              fontSize: 8,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryNote() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFF4F4F2),
          border: Border.all(color: const Color(0xFFE0E3E0)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.info_outline, size: 10, color: _green),
              SizedBox(width: 5),
              Text(
                '2nd delivery today allowed',
                style: TextStyle(color: _muted, fontSize: 8),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuantityStepper() {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F3F1),
        border: Border.all(color: const Color(0xFFD7DDDA)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _StepperButton(
            icon: Icons.remove,
            onTap: () => _setQuantity(_quantity - 0.5),
          ),
          Expanded(
            child: Center(
              child: Text(
                '${_quantity.toStringAsFixed(1)} L',
                style: const TextStyle(
                  color: _ink,
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          _StepperButton(
            icon: Icons.add,
            onTap: () => _setQuantity(_quantity + 0.5),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickSelect() {
    const values = [5.0, 10.0, 12.5, 20.0];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Quick Select',
          style: TextStyle(
            color: _muted,
            fontSize: 8,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            for (final value in values)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 5),
                  child: _QuickSelectChip(
                    label: '${value.toStringAsFixed(value % 1 == 0 ? 0 : 1)} L',
                    selected: _quantity == value,
                    onTap: () => _setQuantity(value),
                  ),
                ),
              ),
            SizedBox(
              width: 34,
              height: 30,
              child: OutlinedButton(
                onPressed: _showQuantityInput,
                style: OutlinedButton.styleFrom(
                  foregroundColor: _ink,
                  padding: EdgeInsets.zero,
                  side: const BorderSide(color: _border),
                  shape: const CircleBorder(),
                ),
                child: const Icon(Icons.dialpad_outlined, size: 14),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAmountRow() {
    final qualityDescription = _fat > 0 || _snf > 0
        ? '+ Fat ${_fat.toStringAsFixed(1)}% / SNF ${_snf.toStringAsFixed(1)}%'
        : '+ Fat / SNF / Reject';
    return Row(
      children: [
        Expanded(
          child: Text(
            'Amount: ₹ ${_formatCurrency(_amount)}',
            style: const TextStyle(
              color: _ink,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        TextButton(
          onPressed: _showFatSnfReject,
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF13549B),
            padding: EdgeInsets.zero,
            minimumSize: const Size(10, 28),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            qualityDescription,
            style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 20, color: _QuickCollectSheetState._ink),
        ),
      ),
    );
  }
}

class _QuickSelectChip extends StatelessWidget {
  const _QuickSelectChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 30,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: selected
              ? Colors.white
              : _QuickCollectSheetState._ink,
          backgroundColor: selected
              ? _QuickCollectSheetState._green
              : Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          side: BorderSide(
            color: selected
                ? _QuickCollectSheetState._green
                : _QuickCollectSheetState._border,
          ),
          shape: const StadiumBorder(),
        ),
        child: Text(
          label,
          maxLines: 1,
          style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

String _formatCurrency(double amount) {
  final value = amount.round();
  final digits = value.toString();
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
