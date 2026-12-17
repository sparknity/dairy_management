import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class QualityCheckResult {
  const QualityCheckResult({
    required this.fat,
    required this.snf,
    required this.rejected,
    required this.rejectedLiters,
    required this.reason,
    required this.autoRate,
  });

  final double fat;
  final double snf;
  final bool rejected;
  final double rejectedLiters;
  final String? reason;
  final double autoRate;
}

class QualityCheckSheet extends StatefulWidget {
  const QualityCheckSheet({
    super.key,
    required this.farmerName,
    required this.session,
    required this.acceptedQuantity,
    required this.animal,
    required this.baseRate,
  });

  final String farmerName;
  final String session;
  final double acceptedQuantity;
  final String animal;
  final double baseRate;

  @override
  State<QualityCheckSheet> createState() => _QualityCheckSheetState();
}

class _QualityCheckSheetState extends State<QualityCheckSheet> {
  static const _green = Color(0xFF2E6B50);
  static const _ink = Color(0xFF202326);
  static const _muted = Color(0xFF596169);
  static const _border = Color(0xFFD8DDDA);
  static const _red = Color(0xFFC81F26);

  final _formKey = GlobalKey<FormState>();
  final _fatController = TextEditingController(text: '6.8');
  final _snfController = TextEditingController(text: '9.0');
  final _rejectedController = TextEditingController(text: '2.0');

  bool _isRejected = true;
  String? _selectedReason = 'Sour';

  @override
  void dispose() {
    _fatController.dispose();
    _snfController.dispose();
    _rejectedController.dispose();
    super.dispose();
  }

  String? _validatePercentage(String? value) {
    if (value == null || value.isEmpty) return 'Required';
    final number = double.tryParse(value);
    if (number == null || number < 0 || number > 100) {
      return 'Enter a value from 0 to 100';
    }
    return null;
  }

  String? _validateRejectedQuantity(String? value) {
    if (!_isRejected) return null;
    final number = double.tryParse(value ?? '');
    if (number == null || number < 0 || number > widget.acceptedQuantity) {
      return 'Use 0 to ${widget.acceptedQuantity} L';
    }
    return null;
  }

  void _saveQuality() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final fat = double.parse(_fatController.text);
    final snf = double.parse(_snfController.text);
    final chartRate = widget.baseRate + 2.8 + (fat - 6.8) + (snf - 9.0);
    Navigator.of(context).pop(
      QualityCheckResult(
        fat: fat,
        snf: snf,
        rejected: _isRejected,
        rejectedLiters: _isRejected
            ? double.parse(_rejectedController.text)
            : 0,
        reason: _isRejected ? _selectedReason : null,
        autoRate: chartRate.clamp(0, double.infinity).toDouble(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE1E5E2)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Optional Quality Check',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildQualityFields(),
                    const SizedBox(height: 8),
                    _buildAutoRate(),
                    const SizedBox(height: 12),
                    _buildRejectToggle(),
                    const SizedBox(height: 9),
                    _buildRejectedQuantity(),
                    const SizedBox(height: 9),
                    _buildReasons(),
                    const SizedBox(height: 9),
                    _buildQualityNote(),
                  ],
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(11, 8, 11, 10),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFFE8EBE8))),
            ),
            child: SizedBox(
              height: 36,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveQuality,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _green,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_outline, size: 13),
                      SizedBox(width: 6),
                      Text(
                        'Save Quality & Collection',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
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
    return Column(
      children: [
        const SizedBox(height: 8),
        Container(
          width: 28,
          height: 3,
          decoration: BoxDecoration(
            color: const Color(0xFFBAC6C0),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.fromLTRB(11, 0, 5, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${widget.farmerName} • ${widget.session}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Accepted: ${widget.acceptedQuantity.toStringAsFixed(1)} L • ${widget.animal} • ₹ ${widget.baseRate.toStringAsFixed(2)} / L',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _muted, fontSize: 8),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, size: 16),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 26,
                  height: 28,
                ),
                tooltip: 'Close quality check',
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: Color(0xFFE8EBE8)),
      ],
    );
  }

  Widget _buildQualityFields() {
    return Row(
      children: [
        Expanded(
          child: _QualityInputCard(
            label: 'FAT %',
            controller: _fatController,
            validator: _validatePercentage,
            onChanged: () => setState(() {}),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QualityInputCard(
            label: 'SNF %',
            controller: _snfController,
            validator: _validatePercentage,
            onChanged: () => setState(() {}),
          ),
        ),
      ],
    );
  }

  Widget _buildAutoRate() {
    final fat = double.tryParse(_fatController.text) ?? 6.8;
    final snf = double.tryParse(_snfController.text) ?? 9.0;
    final autoRate = widget.baseRate + 2.8 + (fat - 6.8) + (snf - 9.0);
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFFD8F5E9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          '✣ Auto-Rate from Chart: ₹ ${autoRate.toStringAsFixed(2)} / L',
          style: const TextStyle(
            color: Color(0xFF17724F),
            fontSize: 8,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildRejectToggle() {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: _isRejected ? const Color(0xFFFFE9E8) : const Color(0xFFF7F7F5),
        border: Border.all(
          color: _isRejected
              ? const Color(0xFFFFC5C2)
              : const Color(0xFFE1E5E2),
        ),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: _isRejected ? _red : _muted,
            size: 15,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              'Mark Rejected / Sour Milk',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _isRejected ? const Color(0xFF8F171C) : _muted,
                fontSize: 8,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Switch(
            value: _isRejected,
            onChanged: (value) => setState(() => _isRejected = value),
            activeTrackColor: _red,
            activeThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFD5DAD7),
            inactiveThumbColor: Colors.white,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }

  Widget _buildRejectedQuantity() {
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 6, 9, 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F4F2),
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Rejected Liters',
            style: TextStyle(color: _ink, fontSize: 7),
          ),
          TextFormField(
            controller: _rejectedController,
            enabled: _isRejected,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
            validator: _validateRejectedQuantity,
            style: const TextStyle(
              color: _ink,
              fontSize: 19,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
            decoration: const InputDecoration(
              suffixText: 'L',
              suffixStyle: TextStyle(
                color: _muted,
                fontSize: 8,
                fontWeight: FontWeight.w500,
              ),
              isDense: true,
              border: InputBorder.none,
              contentPadding: EdgeInsets.only(top: 2, bottom: 1),
              errorStyle: TextStyle(fontSize: 7, height: 0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReasons() {
    const reasons = ['Sour', 'Curdled', 'Water Mix'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Reason', style: TextStyle(color: _muted, fontSize: 7)),
        const SizedBox(height: 5),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final reason in reasons)
              _ReasonChip(
                label: reason,
                selected: _selectedReason == reason,
                enabled: _isRejected,
                onTap: () => setState(() => _selectedReason = reason),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildQualityNote() {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 1),
          child: Icon(Icons.info_outline, size: 11, color: Color(0xFF164C91)),
        ),
        SizedBox(width: 5),
        Expanded(
          child: Text(
            'Rejected milk is logged for quality tracking and never added to saleable tank stock',
            style: TextStyle(
              color: Color(0xFF31475B),
              fontSize: 8,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}

class _QualityInputCard extends StatelessWidget {
  const _QualityInputCard({
    required this.label,
    required this.controller,
    required this.validator,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String? Function(String?) validator;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.fromLTRB(9, 6, 7, 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F4F2),
        border: Border.all(color: _QualityCheckSheetState._border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: _QualityCheckSheetState._ink,
              fontSize: 7,
            ),
          ),
          Expanded(
            child: TextFormField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              key: ValueKey('${label.toLowerCase()}QualityInput'),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              validator: validator,
              onChanged: (_) => onChanged(),
              style: const TextStyle(
                color: _QualityCheckSheetState._ink,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                height: 1,
              ),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.only(top: 2, bottom: 2),
                errorStyle: TextStyle(fontSize: 6, height: 0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReasonChip extends StatelessWidget {
  const _ReasonChip({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? const Color(0xFFFFE2E0) : const Color(0xFFF1F1EF);
    return Material(
      color: enabled ? color : const Color(0xFFF5F5F4),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected && enabled
                  ? const Color(0xFFFFB6B1)
                  : const Color(0xFFE0E3E0),
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: enabled && selected
                  ? const Color(0xFF9B1C20)
                  : const Color(0xFF354047),
              fontSize: 8,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
