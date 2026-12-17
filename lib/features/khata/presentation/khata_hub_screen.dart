import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'customer_form_screen.dart';
import 'customer_khata_screen.dart';
import 'farmer_khata_screen.dart';
import '../../navigation/presentation/dairy_bottom_navigation.dart';

class KhataHubScreen extends StatefulWidget {
  const KhataHubScreen({
    super.key,
    required this.onNavigate,
    this.initialCustomersDue = false,
  });

  final ValueChanged<DairyNavigationTab> onNavigate;
  final bool initialCustomersDue;

  @override
  State<KhataHubScreen> createState() => _KhataHubScreenState();
}

class _KhataHubScreenState extends State<KhataHubScreen> {
  static const _green = Color(0xFF2E6B50);
  static const _ink = Color(0xFF17212B);
  static const _muted = Color(0xFF59656E);
  static const _border = Color(0xFFDCE1DE);
  static const _farmerFilters = ['All', 'Pending', 'Partial', 'Settled'];
  static const _customerFilters = ['All', 'Overdue', 'Partial', 'Settled'];

  final _amountController = TextEditingController();
  final _newNameController = TextEditingController();
  final _newAmountController = TextEditingController();
  final List<_KhataEntry> _farmers = [
    _KhataEntry(
      name: 'Ramesh Kulkarni',
      detail: 'Buffalo • 10 days',
      due: 8420,
    ),
    _KhataEntry(name: 'Sunita Pawar', detail: 'Cow • 8 days', due: 6150),
    _KhataEntry(
      name: 'Vitthal More',
      detail: 'Settled this cycle',
      due: 0,
      isSettled: true,
    ),
  ];
  final List<_KhataEntry> _customers = [
    _KhataEntry(
      name: 'Hotel Annapurna',
      detail: 'Wholesale • 5 days',
      due: 3200,
      isOverdue: true,
      mobile: '+91 98230 11420',
      customerType: 'Hotel / Bulk',
    ),
    _KhataEntry(
      name: 'Mahalaxmi Sweets',
      detail: 'Sweet Shop • 3 days',
      due: 2400,
      isOverdue: true,
      mobile: '+91 98230 11420',
      customerType: 'Sweet Shop',
    ),
    _KhataEntry(
      name: 'Sai Dairy Mart',
      detail: 'Retail • Settled',
      due: 0,
      isSettled: true,
    ),
    _KhataEntry(
      name: 'Shri Foods',
      detail: 'Product supply • 4 days',
      due: 5600,
      paid: 1800,
      isOverdue: true,
    ),
    _KhataEntry(
      name: 'Rahul Dairy',
      detail: 'Milk supply • 2 days',
      due: 3120,
      isOverdue: true,
    ),
    _KhataEntry(
      name: 'Ganesh Stores',
      detail: 'Retail • 6 days',
      due: 0,
      isSettled: true,
    ),
  ];

  late bool _customersDue;
  String _selectedFilter = 'All';
  double _farmerTotal = 42800;
  double _customerTotal = 14320;
  int _pendingFarmers = 14;

  @override
  void initState() {
    super.initState();
    _customersDue = widget.initialCustomersDue;
  }

  List<_KhataEntry> get _currentEntries =>
      _customersDue ? _customers : _farmers;

  List<String> get _currentFilters =>
      _customersDue ? _customerFilters : _farmerFilters;

  double get _currentTotal => _customersDue ? _customerTotal : _farmerTotal;

  List<_KhataEntry> get _visibleEntries {
    return _currentEntries.where((entry) {
      return switch (_selectedFilter) {
        'Pending' => entry.due > 0 && entry.paid == 0,
        'Overdue' => entry.due > 0 && entry.isOverdue,
        'Partial' => entry.due > 0 && entry.paid > 0,
        'Settled' => entry.due <= 0,
        _ => true,
      };
    }).toList();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _newNameController.dispose();
    _newAmountController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 58),
          content: Text(message),
        ),
      );
  }

  void _setAccountType(bool customersDue) {
    setState(() {
      _customersDue = customersDue;
      _selectedFilter = 'All';
    });
  }

  Future<void> _recordPayment(_KhataEntry entry) async {
    _amountController.text = entry.due.toStringAsFixed(0);
    final amount = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_customersDue ? 'Receive Payment' : 'Pay Farmer'),
        content: TextField(
          key: const ValueKey('khataPaymentAmount'),
          controller: _amountController,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
          ],
          decoration: InputDecoration(
            labelText: 'Amount (max ₹ ${_formatCurrency(entry.due)})',
            prefixText: '₹ ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final entered = double.tryParse(_amountController.text);
              if (entered == null || entered <= 0 || entered > entry.due) {
                _showMessage(
                  'Enter an amount up to ₹ ${_formatCurrency(entry.due)}.',
                );
                return;
              }
              Navigator.pop(context, entered);
            },
            child: Text(_customersDue ? 'Receive' : 'Record Payment'),
          ),
        ],
      ),
    );
    if (!mounted || amount == null) return;

    setState(() {
      entry
        ..due -= amount
        ..paid += amount
        ..isSettled = entry.due <= 0;
      if (_customersDue) {
        _customerTotal = math.max(0, _customerTotal - amount);
      } else {
        _farmerTotal = math.max(0, _farmerTotal - amount);
        if (entry.isSettled) _pendingFarmers = math.max(0, _pendingFarmers - 1);
      }
      entry.movements.insert(
        0,
        _KhataMovement(
          title: _customersDue ? 'Payment Received' : 'Payment Made',
          amount: amount,
          date: 'Today, ${TimeOfDay.now().format(context)}',
          detail: _customersDue
              ? 'Received in dairy khata'
              : 'Paid from dairy khata',
        ),
      );
      if (!_customersDue && entry.farmerAccount != null) {
        entry.farmerAccount!
          ..balance = entry.due
          ..paidAndFeed += amount
          ..recentEntries.insert(
            0,
            FarmerKhataTransaction(
              date: 'Today',
              description: 'Payment',
              amount: -amount,
            ),
          );
      }
      if (_customersDue && entry.customerAccount != null) {
        entry.customerAccount!
          ..outstandingBalance = entry.due
          ..receivedTotal += amount
          ..recentEntries.insert(
            0,
            CustomerKhataTransaction(
              date: 'Today',
              description: 'Payment Received',
              amount: -amount,
            ),
          );
      }
      if (entry.due <= 0) {
        entry.detail = 'Settled this cycle';
      }
      _selectedFilter = 'All';
    });
    _showMessage(
      _customersDue
          ? 'Payment received for this session.'
          : 'Payment recorded for this session.',
    );
  }

  Future<void> _viewLedger(_KhataEntry entry) async {
    if (!_customersDue) {
      await _openFarmerKhata(entry);
      return;
    }
    await _openCustomerKhata(entry);
  }

  Future<void> _openCustomerKhata(_KhataEntry entry) async {
    final oldBalance = entry.due;
    final account = entry.customerAccount ??= _createCustomerAccount(entry);
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => CustomerKhataScreen(
          account: account,
          onEditCustomer: () async {
            await _openCustomerForm(entry: entry, updateAggregate: false);
            account
              ..name = entry.name
              ..mobile = entry.mobile
              ..businessType = _customerBusinessType(entry.customerType)
              ..openingBalance = entry.due
              ..supplyTotal = 0
              ..receivedTotal = 0
              ..outstandingBalance = entry.due
              ..isActive = entry.isActive;
          },
        ),
      ),
    );
    if (!mounted) return;

    setState(() {
      entry
        ..due = account.outstandingBalance
        ..isSettled = account.outstandingBalance <= 0
        ..detail = account.outstandingBalance <= 0
            ? 'Settled this cycle'
            : entry.detail;
      _customerTotal += account.outstandingBalance - oldBalance;
    });
  }

  CustomerKhataAccount _createCustomerAccount(_KhataEntry entry) {
    final isHotel = entry.name == 'Hotel Annapurna';
    final isMahalaxmi = entry.name == 'Mahalaxmi Sweets';
    final openingBalance = isHotel
        ? 1200.0
        : isMahalaxmi
        ? entry.due
        : 0.0;
    final supplyTotal = isHotel
        ? 5000.0
        : isMahalaxmi
        ? 0.0
        : entry.due + entry.paid;
    final receivedTotal = isHotel
        ? 3000.0
        : isMahalaxmi
        ? 0.0
        : entry.paid;
    final recentEntries = <CustomerKhataTransaction>[
      if (isHotel) ...[
        const CustomerKhataTransaction(
          date: '11 Dec',
          description: 'Direct Milk & Paneer',
          amount: 1200,
        ),
        const CustomerKhataTransaction(
          date: '08 Dec',
          description: 'UPI Received',
          amount: -2000,
        ),
        const CustomerKhataTransaction(
          date: '05 Dec',
          description: 'Bulk Milk Supply',
          amount: 2800,
        ),
        const CustomerKhataTransaction(
          date: '01 Dec',
          description: 'Opening Balance',
          amount: 1200,
        ),
      ] else if (isMahalaxmi) ...[
        CustomerKhataTransaction(
          date: '01 Dec',
          description: 'Opening Balance',
          amount: entry.due,
        ),
      ] else if (entry.due + entry.paid > 0) ...[
        CustomerKhataTransaction(
          date: '05 Dec',
          description: 'Product Supply',
          amount: entry.due + entry.paid,
        ),
        if (entry.paid > 0)
          CustomerKhataTransaction(
            date: '08 Dec',
            description: 'Payment Received',
            amount: -entry.paid,
          ),
      ],
    ];
    for (final movement in entry.movements.reversed) {
      recentEntries.insert(
        0,
        CustomerKhataTransaction(
          date: 'Today',
          description: 'Payment Received',
          amount: -movement.amount,
        ),
      );
    }

    return CustomerKhataAccount(
      name: entry.name,
      businessType: _customerBusinessType(entry.customerType),
      code: isHotel
          ? 'C-004'
          : isMahalaxmi
          ? 'C-005'
          : 'C-006',
      mobile: entry.mobile,
      openingBalance: openingBalance,
      supplyTotal: supplyTotal,
      receivedTotal: receivedTotal,
      outstandingBalance: entry.due,
      isActive: entry.isActive,
      recentEntries: recentEntries,
    );
  }

  String _customerBusinessType(String customerType) =>
      customerType == 'Hotel / Bulk' ? 'Wholesale' : customerType;

  Future<void> _openFarmerKhata(_KhataEntry entry) async {
    final oldBalance = entry.due;
    final account = entry.farmerAccount ??= _createFarmerAccount(entry);
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => FarmerKhataScreen(account: account),
      ),
    );
    if (!mounted) return;

    setState(() {
      entry
        ..due = account.balance
        ..isSettled = account.balance <= 0;
      _farmerTotal += account.balance - oldBalance;
      if (oldBalance > 0 && account.balance <= 0) {
        _pendingFarmers = math.max(0, _pendingFarmers - 1);
      }
    });
  }

  FarmerKhataAccount _createFarmerAccount(_KhataEntry entry) {
    if (entry.name == 'Ramesh Kulkarni') {
      final recentEntries = <FarmerKhataTransaction>[
        const FarmerKhataTransaction(
          date: '11 Dec',
          description: 'Morning Milk (12.5 L)',
          amount: 730,
        ),
        const FarmerKhataTransaction(
          date: '09 Dec',
          description: 'Cattle Feed (2 Bags)',
          amount: -1200,
        ),
        const FarmerKhataTransaction(
          date: '05 Dec',
          description: 'UPI Payment',
          amount: -5000,
        ),
        const FarmerKhataTransaction(
          date: '01 Dec',
          description: 'Opening Balance',
          amount: 1200,
        ),
      ];
      for (final movement in entry.movements.reversed) {
        recentEntries.insert(
          0,
          FarmerKhataTransaction(
            date: 'Today',
            description: movement.title,
            amount: -movement.amount,
          ),
        );
      }
      final paidAndFeed = 6200 + 8420 - entry.due;
      return FarmerKhataAccount(
        name: entry.name,
        village: 'Village Khed',
        code: 'F-104',
        openingBalance: 1200,
        milkTotal: 13420,
        paidAndFeed: paidAndFeed,
        balance: entry.due,
        recentEntries: recentEntries,
      );
    }
    return FarmerKhataAccount(
      name: entry.name,
      village: 'Village Khed',
      code: 'F-105',
      openingBalance: 0,
      milkTotal: entry.due,
      paidAndFeed: 0,
      balance: entry.due,
      recentEntries: entry.due <= 0
          ? []
          : [
              FarmerKhataTransaction(
                date: '01 Dec',
                description: 'Opening Balance',
                amount: entry.due,
              ),
            ],
    );
  }

  Future<void> _addEntry() async {
    if (_customersDue) {
      await _openCustomerForm();
      return;
    }
    _newNameController.clear();
    _newAmountController.clear();
    final result = await showDialog<({String name, double amount})>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_customersDue ? 'Add Customer Due' : 'Add Farmer Payable'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const ValueKey('newKhataName'),
              controller: _newNameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              key: const ValueKey('newKhataAmount'),
              controller: _newAmountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Opening balance',
                prefixText: '₹ ',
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
              final name = _newNameController.text.trim();
              final amount = double.tryParse(_newAmountController.text);
              if (name.isEmpty || amount == null || amount < 0) {
                _showMessage('Enter a name and a valid balance.');
                return;
              }
              Navigator.pop(context, (name: name, amount: amount));
            },
            child: const Text('Add Entry'),
          ),
        ],
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      _currentEntries.insert(
        0,
        _KhataEntry(
          name: result.name,
          detail: 'Added this cycle',
          due: result.amount,
        ),
      );
      if (_customersDue) {
        _customerTotal += result.amount;
      } else {
        _farmerTotal += result.amount;
        if (result.amount > 0) _pendingFarmers++;
      }
    });
    _showMessage('Khata entry added for this session.');
  }

  Future<void> _openCustomerForm({
    _KhataEntry? entry,
    bool updateAggregate = true,
  }) async {
    final initialData = entry == null
        ? null
        : CustomerFormData(
            name: entry.name,
            mobile: entry.mobile,
            customerType: entry.customerType,
            openingBalanceDue: entry.due,
            isActive: entry.isActive,
          );
    final result = await Navigator.of(context).push<CustomerFormData>(
      MaterialPageRoute(
        builder: (_) => CustomerFormScreen(initialData: initialData),
      ),
    );
    if (!mounted || result == null) return;

    setState(() {
      if (entry == null) {
        final customer = _KhataEntry(
          name: result.name,
          detail: '${result.customerType} • Added today',
          due: result.openingBalanceDue,
          isSettled: result.openingBalanceDue <= 0,
          mobile: result.mobile,
          customerType: result.customerType,
          isActive: result.isActive,
        );
        _customers.insert(0, customer);
        _customerTotal += result.openingBalanceDue;
      } else {
        if (updateAggregate) {
          _customerTotal += result.openingBalanceDue - entry.due;
        }
        entry
          ..name = result.name
          ..mobile = result.mobile
          ..customerType = result.customerType
          ..isActive = result.isActive
          ..due = result.openingBalanceDue
          ..paid = 0
          ..isSettled = result.openingBalanceDue <= 0
          ..isOverdue = false
          ..detail = result.openingBalanceDue <= 0
              ? '${result.customerType} • Settled'
              : '${result.customerType} • Updated';
        final customerAccount = entry.customerAccount;
        if (customerAccount != null) {
          customerAccount
            ..name = entry.name
            ..mobile = entry.mobile
            ..businessType = _customerBusinessType(entry.customerType)
            ..openingBalance = entry.due
            ..supplyTotal = 0
            ..receivedTotal = 0
            ..outstandingBalance = entry.due
            ..isActive = entry.isActive;
        }
      }
    });
    _showMessage(
      entry == null
          ? 'Customer added for this session.'
          : 'Customer updated for this session.',
    );
  }

  void _navigate(DairyNavigationTab tab) {
    if (tab == DairyNavigationTab.khata) return;
    widget.onNavigate(tab);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      body: SafeArea(
        child: CustomPaint(
          painter: _KhataDotPainter(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final panelWidth = math.min(constraints.maxWidth - 32, 440.0);
              final panelHeight = math.min(constraints.maxHeight - 60, 760.0);
              return Padding(
                padding: const EdgeInsets.fromLTRB(6, 12, 6, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 20,
                      child: Padding(
                        padding: EdgeInsets.only(left: 30),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _customersDue
                                ? '19 · Khata Hub — Customers (Due)'
                                : '18 · Khata Hub — Farmers (Pay)',
                            style: TextStyle(
                              color: Color(0xFFA8AFAC),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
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
        border: Border.all(color: const Color(0xFFD7DDDA)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          _buildHeader(),
          _buildAccountTabs(),
          Expanded(
            child: Column(
              children: [
                _buildSummaryCard(),
                _buildFilters(),
                Expanded(child: _buildEntries()),
              ],
            ),
          ),
          DairyBottomNavigation(
            selectedTab: DairyNavigationTab.khata,
            onSelected: _navigate,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 50,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11),
        child: Row(
          children: [
            Container(
              width: 31,
              height: 31,
              decoration: BoxDecoration(
                color: const Color(0xFFBCEBD8),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.account_balance_wallet_outlined,
                color: _green,
                size: 16,
              ),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Khata',
                style: TextStyle(
                  color: _ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Material(
              color: const Color(0xFF2E8060),
              shape: const CircleBorder(),
              child: InkWell(
                key: const ValueKey('addKhataEntry'),
                onTap: _addEntry,
                customBorder: const CircleBorder(),
                child: const SizedBox(
                  width: 35,
                  height: 35,
                  child: Icon(Icons.add, color: Colors.white, size: 20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(11, 3, 11, 0),
      child: Container(
        height: 38,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: const Color(0xFFE9E7E7),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            _AccountTab(
              label: 'Farmers (Pay)',
              selected: !_customersDue,
              onTap: () => _setAccountType(false),
            ),
            _AccountTab(
              label: 'Customers (Due)',
              selected: _customersDue,
              onTap: () => _setAccountType(true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      child: Container(
        padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: _border),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _customersDue
                        ? 'Total Customer Receivable'
                        : 'Total Farmer Payable',
                    style: const TextStyle(color: _ink, fontSize: 8),
                  ),
                ),
                if (_customersDue)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCE9FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_customers.length} Accounts',
                      style: const TextStyle(
                        color: Color(0xFF2457A6),
                        fontSize: 7,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFDDDA),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$_pendingFarmers Pending',
                      style: const TextStyle(
                        color: Color(0xFFB3261E),
                        fontSize: 7,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '₹ ${_formatCurrency(_currentTotal)}',
              style: const TextStyle(
                color: _ink,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _customersDue
                  ? 'Credit balances due from buyers'
                  : '10-Day Cycle: 01–10 Dec',
              style: const TextStyle(color: _muted, fontSize: 8),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return SizedBox(
      height: 47,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 5),
        itemCount: _currentFilters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final filter = _currentFilters[index];
          final selected = _selectedFilter == filter;
          return OutlinedButton(
            key: ValueKey('khataFilter$filter'),
            onPressed: () => setState(() => _selectedFilter = filter),
            style: OutlinedButton.styleFrom(
              backgroundColor: selected ? _green : Colors.white,
              foregroundColor: selected ? Colors.white : _ink,
              side: BorderSide(color: selected ? _green : _border),
              padding: const EdgeInsets.symmetric(horizontal: 11),
              shape: const StadiumBorder(),
            ),
            child: Text(
              filter,
              style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w600),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEntries() {
    final entries = _visibleEntries;
    if (entries.isEmpty) {
      return const Center(
        child: Text(
          'No entries in this filter.',
          style: TextStyle(color: _muted, fontSize: 10),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) => _buildEntryCard(entries[index]),
    );
  }

  Widget _buildEntryCard(_KhataEntry entry) {
    final isSettled = entry.due <= 0;
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 9, 10, 9),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  entry.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '₹ ${_formatCurrency(entry.due)}',
                style: TextStyle(
                  color: isSettled ? _green : const Color(0xFFCC2020),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            entry.detail,
            style: const TextStyle(color: _muted, fontSize: 8),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: ValueKey('viewKhata${entry.name}'),
                  onPressed: () => _viewLedger(entry),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _ink,
                    side: const BorderSide(color: Color(0xFFADB8B3)),
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 34),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'View',
                    style: TextStyle(fontSize: 8, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              if (!isSettled && entry.isActive) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    key: ValueKey('payKhata${entry.name}'),
                    onPressed: () => _recordPayment(entry),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _green,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 34),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: Text(
                      _customersDue ? 'Receive' : 'Pay',
                      style: const TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _AccountTab extends StatelessWidget {
  const _AccountTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: _KhataHubScreenState._ink,
              fontSize: 8,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _KhataEntry {
  _KhataEntry({
    required this.name,
    required this.detail,
    required this.due,
    this.paid = 0,
    this.isSettled = false,
    this.isOverdue = false,
    this.mobile = '',
    this.customerType = 'Retail',
    this.isActive = true,
  });

  String name;
  String detail;
  double due;
  double paid;
  bool isSettled;
  bool isOverdue;
  String mobile;
  String customerType;
  bool isActive;
  FarmerKhataAccount? farmerAccount;
  CustomerKhataAccount? customerAccount;
  final List<_KhataMovement> movements = [];
}

class _KhataMovement {
  const _KhataMovement({
    required this.title,
    required this.amount,
    required this.date,
    required this.detail,
  });

  final String title;
  final double amount;
  final String date;
  final String detail;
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

class _KhataDotPainter extends CustomPainter {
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
