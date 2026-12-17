import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'farmer_payment_screen.dart';

class FarmerKhataAccount {
  FarmerKhataAccount({
    required this.name,
    required this.village,
    required this.code,
    required this.openingBalance,
    required this.milkTotal,
    required this.paidAndFeed,
    required this.balance,
    required this.recentEntries,
  });

  final String name;
  final String village;
  final String code;
  final double openingBalance;
  final double milkTotal;
  double paidAndFeed;
  double balance;
  final List<FarmerKhataTransaction> recentEntries;
}

class FarmerKhataTransaction {
  const FarmerKhataTransaction({
    required this.date,
    required this.description,
    required this.amount,
  });

  final String date;
  final String description;
  final double amount;
}

class FarmerKhataScreen extends StatefulWidget {
  const FarmerKhataScreen({super.key, required this.account});

  final FarmerKhataAccount account;

  @override
  State<FarmerKhataScreen> createState() => _FarmerKhataScreenState();
}

class _FarmerKhataScreenState extends State<FarmerKhataScreen> {
  static const _green = Color(0xFF2E6B50);
  static const _ink = Color(0xFF17212B);
  static const _muted = Color(0xFF59656E);
  static const _border = Color(0xFFDCE1DE);
  static const _cycle = '01–10 Dec';
  final _amountController = TextEditingController();

  FarmerKhataAccount get _account => widget.account;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _recordPayment() async {
    final completed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => FarmerPaymentScreen(account: _account),
      ),
    );
    if (!mounted || completed != true) return;
    setState(() {});
    _showMessage('Payment recorded for this session.');
  }

  Future<void> _recordAdvanceOrFeed() async {
    _amountController.clear();
    var type = 'Advance';
    String? errorMessage;
    final result = await showDialog<({String type, double amount})>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Advance / Feed'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  for (final option in const ['Advance', 'Cattle Feed']) ...[
                    Expanded(
                      child: InkWell(
                        key: ValueKey('farmerAdjustmentType$option'),
                        onTap: () => setDialogState(() => type = option),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          height: 30,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: type == option
                                ? const Color(0xFFE4F0EA)
                                : Colors.white,
                            border: Border.all(
                              color: type == option ? _green : _border,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            option,
                            style: TextStyle(
                              color: _ink,
                              fontSize: 9,
                              fontWeight: type == option
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (option == 'Advance') const SizedBox(width: 6),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                key: const ValueKey('farmerAdjustmentAmount'),
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                decoration: InputDecoration(
                  labelText: 'Amount',
                  prefixText: '₹ ',
                  errorText: errorMessage,
                ),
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
                final amount = double.tryParse(_amountController.text);
                if (amount == null || amount <= 0) {
                  setDialogState(
                    () => errorMessage = 'Enter an amount greater than zero.',
                  );
                  return;
                }
                Navigator.pop(dialogContext, (type: type, amount: amount));
              },
              child: const Text('Add Entry'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      _account
        ..balance -= result.amount
        ..paidAndFeed += result.amount;
      _account.recentEntries.insert(
        0,
        FarmerKhataTransaction(
          date: _todayLabel(),
          description: result.type,
          amount: -result.amount,
        ),
      );
    });
    _showMessage('${result.type} recorded for this session.');
  }

  Future<void> _requestCorrection(FarmerKhataTransaction entry) async {
    final requested = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Request Correction'),
        content: Text(
          'Request a correction or reversal for "${entry.description}" '
          '(${entry.date})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Request Review'),
          ),
        ],
      ),
    );
    if (requested == true && mounted) {
      _showMessage('Correction request sent for owner review.');
    }
  }

  Future<void> _showPdfPreview() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Farmer Khata PDF'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_account.name),
            const SizedBox(height: 8),
            Text('Net pending balance: ₹ ${_formatCurrency(_account.balance)}'),
            Text('Cycle: $_cycle'),
            const SizedBox(height: 8),
            const Text('PDF export is not connected in this demo.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          content: Text(message),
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
            final panelWidth = math.min(constraints.maxWidth - 28, 440.0);
            final panelHeight = math.min(constraints.maxHeight - 52, 740.0);
            return CustomPaint(
              painter: _FarmerKhataDotPainter(),
              child: SizedBox.expand(
                child: Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 20,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 14),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '21 · Farmer Khata — ${_account.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFFA8AFAC),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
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
          _buildHeader(),
          const Divider(height: 1, color: Color(0xFFE8EBE8)),
          _buildBalanceCard(),
          const SizedBox(height: 7),
          _buildActions(),
          const SizedBox(height: 9),
          _buildRecentHeader(),
          Expanded(child: _buildRecentEntries()),
          const Padding(
            padding: EdgeInsets.fromLTRB(6, 3, 6, 7),
            child: Text(
              'Tap any entry to request correction or reversal',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 41,
      child: Row(
        children: [
          IconButton(
            key: const ValueKey('farmerKhataBack'),
            onPressed: () => Navigator.of(context).pop(),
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
                Text(
                  _account.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${_account.village} • #${_account.code}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _muted, fontSize: 6),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: OutlinedButton.icon(
              key: const ValueKey('farmerKhataPdf'),
              onPressed: _showPdfPreview,
              icon: const Icon(Icons.picture_as_pdf_outlined, size: 8),
              label: const Text('PDF', style: TextStyle(fontSize: 6)),
              style: OutlinedButton.styleFrom(
                foregroundColor: _ink,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                minimumSize: const Size(0, 21),
                side: const BorderSide(color: _border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 7, 8, 0),
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 7, 8, 6),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: _border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Net Pending Balance',
                    style: TextStyle(color: _ink, fontSize: 7),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F1EF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    _cycle,
                    style: TextStyle(color: _ink, fontSize: 5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              '₹ ${_formatCurrency(_account.balance)}',
              style: const TextStyle(
                color: _ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Opening ₹ ${_formatCurrency(_account.openingBalance)} + '
              'Milk ₹ ${_formatCurrency(_account.milkTotal)} - '
              'Paid & Feed ₹ ${_formatCurrency(_account.paidAndFeed)}',
              style: const TextStyle(
                color: _muted,
                fontSize: 5.5,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 25,
              child: ElevatedButton.icon(
                key: const ValueKey('farmerKhataPayMoney'),
                onPressed: _account.balance > 0 ? _recordPayment : null,
                icon: const Icon(Icons.payments_outlined, size: 8),
                label: const Text('Pay Money', style: TextStyle(fontSize: 6)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _green,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFB7C7BF),
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: SizedBox(
              height: 25,
              child: OutlinedButton.icon(
                key: const ValueKey('farmerKhataAdvanceFeed'),
                onPressed: _recordAdvanceOrFeed,
                icon: const Icon(Icons.add, size: 8),
                label: const Text(
                  'Advance / Feed',
                  style: TextStyle(fontSize: 6),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _ink,
                  padding: EdgeInsets.zero,
                  side: const BorderSide(color: _border),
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

  Widget _buildRecentHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 3),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'RECENT ENTRIES',
              style: TextStyle(
                color: _muted,
                fontSize: 6,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.25,
              ),
            ),
          ),
          Text(
            '${_account.recentEntries.length} entries',
            style: const TextStyle(color: _muted, fontSize: 5),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentEntries() {
    if (_account.recentEntries.isEmpty) {
      return const Center(
        child: Text(
          'No recent entries',
          style: TextStyle(color: _muted, fontSize: 7),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      itemCount: _account.recentEntries.length,
      separatorBuilder: (_, _) =>
          const Divider(height: 1, thickness: 0.5, color: Color(0xFFE9E9E7)),
      itemBuilder: (context, index) {
        final entry = _account.recentEntries[index];
        final positive = entry.amount >= 0;
        return InkWell(
          key: ValueKey('farmerKhataEntry$index'),
          onTap: () => _requestCorrection(entry),
          child: SizedBox(
            height: 25,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${entry.date} • ${entry.description}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: _ink, fontSize: 6),
                  ),
                ),
                const SizedBox(width: 3),
                Text(
                  '${positive ? '+' : '−'} ₹ ${_formatCurrency(entry.amount.abs())}',
                  style: TextStyle(
                    color: positive ? _green : const Color(0xFFB3261E),
                    fontSize: 6,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      },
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

class _FarmerKhataDotPainter extends CustomPainter {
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
