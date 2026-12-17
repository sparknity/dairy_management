import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'farmer_khata_screen.dart';

class FarmerPaymentScreen extends StatefulWidget {
  const FarmerPaymentScreen({super.key, required this.account});

  final FarmerKhataAccount account;

  @override
  State<FarmerPaymentScreen> createState() => _FarmerPaymentScreenState();
}

class _FarmerPaymentScreenState extends State<FarmerPaymentScreen> {
  static const _green = Color(0xFF2E6B50);
  static const _ink = Color(0xFF17212B);
  static const _muted = Color(0xFF59656E);
  static const _border = Color(0xFFDCE1DE);
  static const _upiId = 'upi@shreeganeshdairy';

  late final TextEditingController _amountController;
  final _noteController = TextEditingController(text: 'Morning payout');
  String _selectedMode = 'UPI';
  String? _errorMessage;

  double get _amount =>
      double.tryParse(_amountController.text.replaceAll(',', '')) ?? 0;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: _formatCurrency(math.min(widget.account.balance, 5000)),
    );
    _amountController.addListener(_handleAmountChanged);
  }

  @override
  void dispose() {
    _amountController
      ..removeListener(_handleAmountChanged)
      ..dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _handleAmountChanged() {
    setState(() => _errorMessage = null);
  }

  void _setPreset(double amount) {
    _amountController.text = _formatCurrency(amount);
    _amountController.selection = TextSelection.collapsed(
      offset: _amountController.text.length,
    );
  }

  Future<void> _copyUpi() async {
    await Clipboard.setData(const ClipboardData(text: _upiId));
    if (mounted) _showMessage('Dairy UPI ID copied.');
  }

  void _confirmPayment() {
    if (_amount <= 0 || _amount > widget.account.balance) {
      setState(() {
        _errorMessage =
            'Enter an amount between ₹ 1 and ₹ '
            '${_formatCurrency(widget.account.balance)}.';
      });
      return;
    }

    final modeDescription = _selectedMode == 'UPI'
        ? 'UPI Payment'
        : _selectedMode == 'Feed / Advance'
        ? 'Feed / Advance'
        : '$_selectedMode Payment';
    final detail = _noteController.text.trim();

    setState(() {
      widget.account
        ..balance -= _amount
        ..paidAndFeed += _amount;
      widget.account.recentEntries.insert(
        0,
        FarmerKhataTransaction(
          date: _todayLabel(),
          description: detail.isEmpty
              ? modeDescription
              : '$modeDescription • $detail',
          amount: -_amount,
        ),
      );
    });
    Navigator.of(context).pop(true);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(behavior: SnackBarBehavior.floating, content: Text(message)),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final panelWidth = math.min(constraints.maxWidth - 30, 440.0);
            final panelHeight = math.min(constraints.maxHeight - 86, 740.0);
            return CustomPaint(
              painter: _FarmerPaymentDotPainter(),
              child: SizedBox.expand(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(
                    children: [
                      const SizedBox(
                        height: 20,
                        child: Padding(
                          padding: EdgeInsets.only(left: 16),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '23 · Record Payment',
                              style: TextStyle(
                                color: Color(0xFFA8AFAC),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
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
              padding: const EdgeInsets.fromLTRB(8, 7, 8, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildAccountCard(),
                  const SizedBox(height: 6),
                  _buildAmountCard(),
                  const SizedBox(height: 7),
                  const Text(
                    'Choose Mode',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 6,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  _buildPaymentModes(),
                  if (_selectedMode == 'UPI') ...[
                    const SizedBox(height: 6),
                    _buildUpiCard(),
                  ],
                  const SizedBox(height: 5),
                  _buildNoteField(),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: Color(0xFFB3261E),
                        fontSize: 6,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 7),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFFE8EBE8))),
            ),
            child: SizedBox(
              height: 27,
              width: double.infinity,
              child: ElevatedButton.icon(
                key: const ValueKey('confirmFarmerPayment'),
                onPressed: _confirmPayment,
                icon: const Icon(Icons.check_circle_outline, size: 9),
                label: Text(
                  'Confirm ₹ ${_formatCurrency(_amount)} Payment',
                  style: const TextStyle(
                    fontSize: 7,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _green,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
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
      height: 34,
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, size: 13),
            color: _ink,
            tooltip: 'Back',
            visualDensity: VisualDensity.compact,
          ),
          const Expanded(
            child: Text(
              'Record Payment',
              style: TextStyle(
                color: _ink,
                fontSize: 8,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFE6E7E4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'Khata',
              style: TextStyle(color: _muted, fontSize: 5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountCard() {
    return _card(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.account.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 7,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Text(
                  'Farmer Account',
                  style: TextStyle(color: _muted, fontSize: 6),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'Balance Due',
                style: TextStyle(color: _muted, fontSize: 5),
              ),
              Text(
                '₹ ${_formatCurrency(widget.account.balance)}',
                style: const TextStyle(
                  color: _ink,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAmountCard() {
    return _card(
      padding: const EdgeInsets.fromLTRB(7, 6, 7, 6),
      child: Column(
        children: [
          const Text(
            'ENTER AMOUNT',
            style: TextStyle(
              color: _muted,
              fontSize: 5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
          SizedBox(
            height: 26,
            child: TextField(
              key: const ValueKey('farmerPaymentAmount'),
              controller: _amountController,
              textAlign: TextAlign.center,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d,.]')),
              ],
              style: const TextStyle(
                color: _ink,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
              decoration: const InputDecoration(
                prefixText: '₹ ',
                isDense: true,
                contentPadding: EdgeInsets.only(bottom: 2),
                border: UnderlineInputBorder(
                  borderSide: BorderSide(color: _border),
                ),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: _border),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: _green),
                ),
              ),
            ),
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _presetButton(
                label: 'Full ₹ ${_formatCurrency(widget.account.balance)}',
                amount: widget.account.balance,
              ),
              const SizedBox(width: 5),
              _presetButton(
                label: 'Half ₹ ${_formatCurrency(widget.account.balance / 2)}',
                amount: widget.account.balance / 2,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _presetButton({required String label, required double amount}) {
    return SizedBox(
      height: 19,
      child: OutlinedButton(
        key: ValueKey(
          'farmerPaymentPreset${label.startsWith('Full') ? 'Full' : 'Half'}',
        ),
        onPressed: () => _setPreset(amount),
        style: OutlinedButton.styleFrom(
          backgroundColor: const Color(0xFFF0EFED),
          foregroundColor: _ink,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          side: BorderSide.none,
          shape: const StadiumBorder(),
        ),
        child: Text(label, style: const TextStyle(fontSize: 5)),
      ),
    );
  }

  Widget _buildPaymentModes() {
    return Column(
      children: [
        for (final row in const [
          ['UPI', 'Cash'],
          ['Bank', 'Feed / Advance'],
        ]) ...[
          Row(
            children: [
              for (final mode in row) ...[
                Expanded(child: _modeCard(mode)),
                if (mode == row.first) const SizedBox(width: 5),
              ],
            ],
          ),
          if (row.first == 'UPI') const SizedBox(height: 5),
        ],
      ],
    );
  }

  Widget _modeCard(String mode) {
    final selected = mode == _selectedMode;
    final (icon, subtitle) = switch (mode) {
      'UPI' => (Icons.qr_code_2, 'Instant QR'),
      'Cash' => (Icons.payments_outlined, 'Counter Cash'),
      'Bank' => (Icons.account_balance_outlined, 'NEFT / IMPS'),
      _ => (Icons.inventory_2_outlined, 'Deduction'),
    };
    return InkWell(
      key: ValueKey('farmerPaymentMode$mode'),
      onTap: () => setState(() {
        _selectedMode = mode;
        _errorMessage = null;
      }),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        height: 45,
        padding: const EdgeInsets.fromLTRB(6, 4, 4, 3),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: selected ? _green : _border),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 9, color: selected ? _green : _ink),
                const Spacer(),
                if (selected)
                  const Icon(Icons.check_circle, size: 8, color: _green),
              ],
            ),
            const SizedBox(height: 1),
            Text(
              mode,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _ink,
                fontSize: 6,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: _muted, fontSize: 5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpiCard() {
    return _card(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      child: Row(
        children: [
          Container(
            width: 23,
            height: 23,
            decoration: BoxDecoration(
              color: const Color(0xFFF2F3F0),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(Icons.qr_code_2, color: _ink, size: 16),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Dairy UPI ID',
                  style: TextStyle(color: _muted, fontSize: 5),
                ),
                Text(
                  _upiId,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _ink,
                    fontSize: 6,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            key: const ValueKey('copyFarmerUpi'),
            onPressed: _copyUpi,
            style: TextButton.styleFrom(
              minimumSize: const Size(30, 22),
              padding: const EdgeInsets.symmetric(horizontal: 5),
              backgroundColor: const Color(0xFFF0EFED),
              foregroundColor: _ink,
              shape: const StadiumBorder(),
            ),
            child: const Text('Copy', style: TextStyle(fontSize: 5)),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'UTR / Note (Optional)',
          style: TextStyle(color: _ink, fontSize: 5),
        ),
        const SizedBox(height: 3),
        SizedBox(
          height: 25,
          child: TextField(
            key: const ValueKey('farmerPaymentNote'),
            controller: _noteController,
            style: const TextStyle(color: _ink, fontSize: 6),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF5F4F2),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 7,
                vertical: 6,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: const BorderSide(color: _border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: const BorderSide(color: _border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: const BorderSide(color: _green),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _card({required Widget child, required EdgeInsetsGeometry padding}) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(7),
      ),
      child: child,
    );
  }
}

String _todayLabel() {
  const months = [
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
  ];
  final now = DateTime.now();
  return '${now.day} ${months[now.month - 1]}';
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

class _FarmerPaymentDotPainter extends CustomPainter {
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
