import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class CustomerKhataAccount {
  CustomerKhataAccount({
    required this.name,
    required this.businessType,
    required this.code,
    required this.mobile,
    required this.openingBalance,
    required this.supplyTotal,
    required this.receivedTotal,
    required this.outstandingBalance,
    required this.isActive,
    required this.recentEntries,
  });

  String name;
  String businessType;
  final String code;
  String mobile;
  double openingBalance;
  double supplyTotal;
  double receivedTotal;
  double outstandingBalance;
  bool isActive;
  final List<CustomerKhataTransaction> recentEntries;
}

class CustomerKhataTransaction {
  const CustomerKhataTransaction({
    required this.date,
    required this.description,
    required this.amount,
  });

  final String date;
  final String description;
  final double amount;
}

class CustomerKhataScreen extends StatefulWidget {
  const CustomerKhataScreen({
    super.key,
    required this.account,
    required this.onEditCustomer,
  });

  final CustomerKhataAccount account;
  final Future<void> Function() onEditCustomer;

  @override
  State<CustomerKhataScreen> createState() => _CustomerKhataScreenState();
}

class _CustomerKhataScreenState extends State<CustomerKhataScreen> {
  static const _green = Color(0xFF2E6B50);
  static const _ink = Color(0xFF17212B);
  static const _muted = Color(0xFF59656E);
  static const _border = Color(0xFFDCE1DE);
  static const _cycle = 'Due Cycle';

  final _amountController = TextEditingController();

  CustomerKhataAccount get _account => widget.account;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _receiveMoney() async {
    _amountController.clear();
    String? errorMessage;
    final amount = await showDialog<double>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Receive Money'),
          content: TextField(
            key: const ValueKey('customerKhataPaymentAmount'),
            controller: _amountController,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
            decoration: InputDecoration(
              labelText:
                  'Amount (max ₹ ${_formatCurrency(_account.outstandingBalance)})',
              prefixText: '₹ ',
              errorText: errorMessage,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final entered = double.tryParse(_amountController.text);
                if (entered == null ||
                    entered <= 0 ||
                    entered > _account.outstandingBalance) {
                  setDialogState(
                    () => errorMessage =
                        'Enter an amount up to ₹ '
                        '${_formatCurrency(_account.outstandingBalance)}.',
                  );
                  return;
                }
                Navigator.pop(dialogContext, entered);
              },
              child: const Text('Receive'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || amount == null) return;

    setState(() {
      _account
        ..outstandingBalance -= amount
        ..receivedTotal += amount;
      _account.recentEntries.insert(
        0,
        CustomerKhataTransaction(
          date: _todayLabel(),
          description: 'Payment Received',
          amount: -amount,
        ),
      );
    });
    _showMessage('Payment received for this session.');
  }

  Future<void> _showReminder() async {
    final message =
        'Hello ${_account.name}, a payment of ₹ '
        '${_formatCurrency(_account.outstandingBalance)} is due at our dairy. '
        'Please let us know when it is convenient to settle the balance.';
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('WhatsApp Reminder'),
        content: SelectableText(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: message));
              if (!context.mounted) return;
              Navigator.pop(context);
              _showMessage('Reminder copied. Paste it into WhatsApp to send.');
            },
            icon: const Icon(Icons.copy, size: 15),
            label: const Text('Copy Message'),
          ),
        ],
      ),
    );
  }

  Future<void> _viewEntry(CustomerKhataTransaction entry) async {
    final requestAdjustment = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Khata Entry'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${entry.date} • ${entry.description}'),
            const SizedBox(height: 8),
            Text(
              '${entry.amount >= 0 ? '+' : '−'} ₹ '
              '${_formatCurrency(entry.amount.abs())}',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('File Adjustment'),
          ),
        ],
      ),
    );
    if (requestAdjustment == true && mounted) {
      _showMessage('Adjustment request sent for owner review.');
    }
  }

  Future<void> _showPdfPreview() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Customer Khata PDF'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_account.name),
            const SizedBox(height: 8),
            Text(
              'Outstanding due: ₹ '
              '${_formatCurrency(_account.outstandingBalance)}',
            ),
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

  Future<void> _editCustomer() async {
    await widget.onEditCustomer();
    if (mounted) setState(() {});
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
              painter: _CustomerKhataDotPainter(),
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
                              '22 · Customer Khata — ${_account.name}',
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
              'Tap any entry to view details or file adjustment',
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
            key: const ValueKey('customerKhataBack'),
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back, size: 15),
            color: _ink,
            tooltip: 'Back',
            visualDensity: VisualDensity.compact,
          ),
          Expanded(
            child: InkWell(
              key: const ValueKey('customerKhataEditCustomer'),
              onTap: _editCustomer,
              child: Tooltip(
                message: 'Edit customer',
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
                      '${_account.businessType} • #${_account.code}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _muted, fontSize: 6),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: OutlinedButton.icon(
              key: const ValueKey('customerKhataPdf'),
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
                    'Total Outstanding Due',
                    style: TextStyle(color: _ink, fontSize: 7),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCE9FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    _cycle,
                    style: TextStyle(color: Color(0xFF2457A6), fontSize: 5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              '₹ ${_formatCurrency(_account.outstandingBalance)}',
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
              'Supply ₹ ${_formatCurrency(_account.supplyTotal)} - '
              'Received ₹ ${_formatCurrency(_account.receivedTotal)}',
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
              child: ElevatedButton(
                key: const ValueKey('customerKhataReceiveMoney'),
                onPressed: _account.isActive && _account.outstandingBalance > 0
                    ? _receiveMoney
                    : null,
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
                child: const Text(
                  'Receive Money',
                  style: TextStyle(fontSize: 6, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: SizedBox(
              height: 25,
              child: OutlinedButton.icon(
                key: const ValueKey('customerKhataReminder'),
                onPressed: _showReminder,
                icon: const Icon(Icons.chat_outlined, size: 8),
                label: const Text(
                  'WhatsApp Reminder',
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
          key: ValueKey('customerKhataEntry$index'),
          onTap: () => _viewEntry(entry),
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

class _CustomerKhataDotPainter extends CustomPainter {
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
