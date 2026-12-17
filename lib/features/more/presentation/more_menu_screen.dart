import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../audit/presentation/owner_audit_log_screen.dart';
import '../../auth/presentation/staff_sign_in_screen.dart';
import '../../closing/presentation/daily_closing_screen.dart';
import '../../inventory/presentation/stock_inventory_screen.dart';
import '../../khata/presentation/khata_hub_screen.dart';
import '../../navigation/presentation/dairy_bottom_navigation.dart';
import '../../reports/presentation/reports_analytics_screen.dart';
import '../../rates/presentation/milk_rates_screen.dart';
import '../../staff/presentation/staff_permissions_screen.dart';
import '../../sync/presentation/offline_sync_screen.dart';
import 'approvals_unlock_screen.dart';

class MoreMenuScreen extends StatefulWidget {
  const MoreMenuScreen({super.key, required this.onNavigate});

  final ValueChanged<DairyNavigationTab> onNavigate;

  @override
  State<MoreMenuScreen> createState() => _MoreMenuScreenState();
}

class _MoreMenuScreenState extends State<MoreMenuScreen> {
  static const _green = Color(0xFF2E6B50);
  static const _ink = Color(0xFF17212B);
  static const _muted = Color(0xFF59656E);
  static const _border = Color(0xFFDCE1DE);
  static const _operations = [
    _MenuItem(
      title: 'Stock Inventory',
      icon: Icons.inventory_2_outlined,
      badge: '1 Low',
      badgeColor: Color(0xFFFFDDDA),
      badgeTextColor: Color(0xFFB3261E),
      action: _MenuAction.inventory,
    ),
    _MenuItem(
      title: 'Daily Closing',
      icon: Icons.event_available_outlined,
      badge: 'Pending',
      badgeColor: Color(0xFFDCE9FF),
      badgeTextColor: Color(0xFF2457A6),
      action: _MenuAction.closing,
    ),
    _MenuItem(
      title: 'Customers & Opening Dues',
      icon: Icons.groups_outlined,
      action: _MenuAction.customers,
    ),
  ];
  static const _ownerControls = [
    _MenuItem(
      title: 'Milk Rates & FAT/SNF',
      icon: Icons.tune,
      action: _MenuAction.rates,
    ),
    _MenuItem(
      title: 'Approvals & Unlocks',
      icon: Icons.verified_user_outlined,
      badge: '2 Pending',
      badgeColor: Color(0xFFDCE9FF),
      badgeTextColor: Color(0xFF2457A6),
      action: _MenuAction.approvals,
    ),
    _MenuItem(
      title: 'Staff & Permissions',
      icon: Icons.badge_outlined,
      action: _MenuAction.staff,
    ),
    _MenuItem(
      title: 'Opening Stock & Balances',
      icon: Icons.account_balance_wallet_outlined,
      action: _MenuAction.openingBalances,
    ),
    _MenuItem(
      title: 'Owner Audit Log',
      icon: Icons.history,
      action: _MenuAction.auditLog,
    ),
  ];
  static const _reportItems = [
    _MenuItem(
      title: 'View Reports & Export PDF / Excel',
      icon: Icons.description_outlined,
      action: _MenuAction.reports,
    ),
  ];
  static const _accountItems = [
    _MenuItem(
      title: 'Language (EN / मराठी / हिंदी)',
      icon: Icons.translate,
      action: _MenuAction.language,
    ),
    _MenuItem(
      title: 'Offline Sync & Data Backup',
      icon: Icons.cloud_sync_outlined,
      action: _MenuAction.sync,
    ),
    _MenuItem(
      title: 'Logout',
      icon: Icons.logout,
      action: _MenuAction.logout,
      isDestructive: true,
    ),
  ];

  String _language = 'English';
  final bool _syncComplete = true;
  int _pendingApprovalCount = 2;
  Map<String, double> _milkRates = {};

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _selectTab(DairyNavigationTab tab) {
    if (tab == DairyNavigationTab.more) return;
    widget.onNavigate(tab);
  }

  Future<void> _openItem(_MenuAction action) async {
    switch (action) {
      case _MenuAction.inventory:
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(builder: (_) => const StockInventoryScreen()),
        );
      case _MenuAction.closing:
        final approved = await Navigator.of(context).push<bool>(
          MaterialPageRoute<bool>(builder: (_) => const DailyClosingScreen()),
        );
        if (mounted && approved == true) {
          setState(() {});
          _showMessage('Daily closing approved for this session.');
        }
      case _MenuAction.customers:
        await _openCustomers();
      case _MenuAction.rates:
        final savedRates = await Navigator.of(context)
            .push<Map<String, double>>(
              MaterialPageRoute<Map<String, double>>(
                builder: (_) => MilkRatesScreen(
                  initialRates: _milkRates.isEmpty ? null : _milkRates,
                ),
              ),
            );
        if (mounted && savedRates != null) {
          setState(() => _milkRates = savedRates);
          _showMessage('Milk rates saved for this session.');
        }
      case _MenuAction.approvals:
        final pendingCount = await Navigator.of(context).push<int>(
          MaterialPageRoute<int>(builder: (_) => const ApprovalsUnlockScreen()),
        );
        if (mounted && pendingCount != null) {
          setState(() => _pendingApprovalCount = pendingCount);
        }
      case _MenuAction.staff:
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => const StaffPermissionsScreen(),
          ),
        );
      case _MenuAction.openingBalances:
        await _showOpeningBalances();
      case _MenuAction.auditLog:
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(builder: (_) => const OwnerAuditLogScreen()),
        );
      case _MenuAction.reports:
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => const ReportsAnalyticsScreen(),
          ),
        );
      case _MenuAction.language:
        await _chooseLanguage();
      case _MenuAction.sync:
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(builder: (_) => const OfflineSyncScreen()),
        );
      case _MenuAction.logout:
        await _logout();
    }
  }

  Future<void> _openCustomers() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => KhataHubScreen(
          initialCustomersDue: true,
          onNavigate: (tab) {
            Navigator.of(context).pop();
            widget.onNavigate(tab);
          },
        ),
      ),
    );
  }

  Future<void> _showOpeningBalances() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Opening Stock & Balances',
                style: TextStyle(
                  color: _ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              const _OpeningBalanceRow(label: 'Cow Milk', value: '120 L'),
              const _OpeningBalanceRow(label: 'Buffalo Milk', value: '95 L'),
              const _OpeningBalanceRow(
                label: 'Farmer Payables',
                value: '₹ 12,400',
              ),
              const _OpeningBalanceRow(
                label: 'Customer Dues',
                value: '₹ 5,800',
              ),
              const SizedBox(height: 8),
              const Text(
                'Opening baseline is read-only after go-live.',
                style: TextStyle(color: _muted, fontSize: 11),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _openCustomers();
                },
                child: const Text('Review Customer Dues'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _chooseLanguage() async {
    final language = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Choose Language'),
        children: [
          RadioGroup<String>(
            groupValue: _language,
            onChanged: (value) => Navigator.pop(context, value),
            child: Column(
              children: [
                for (final option in const ['English', 'मराठी', 'हिंदी'])
                  RadioListTile<String>(value: option, title: Text(option)),
              ],
            ),
          ),
        ],
      ),
    );
    if (!mounted || language == null) return;
    setState(() => _language = language);
    _showMessage('Language set to $language for this session.');
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('Return to the DairyLedger welcome screen?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const StaffSignInScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      body: SafeArea(
        child: CustomPaint(
          painter: _MoreMenuDotPainter(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final panelWidth = math.min(constraints.maxWidth - 32, 440.0);
              final panelHeight = math.min(constraints.maxHeight - 52, 900.0);
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(
                      height: 20,
                      child: Padding(
                        padding: EdgeInsets.only(left: 8),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '26 · More Menu',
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
          const Divider(height: 1, color: Color(0xFFE8EBE8)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
              children: [
                _buildSection('OPERATIONS', _operations),
                const SizedBox(height: 11),
                _buildSection('OWNER CONTROLS', _ownerControls),
                const SizedBox(height: 11),
                _buildSection('REPORTS', _reportItems),
                const SizedBox(height: 11),
                _buildSection('ACCOUNT & SYNC', _accountItems),
              ],
            ),
          ),
          DairyBottomNavigation(
            selectedTab: DairyNavigationTab.more,
            onSelected: _selectTab,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 49,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: const Color(0xFFBCEBD8),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.water_drop, color: _green, size: 15),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Menu',
                style: TextStyle(
                  color: _ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFD8F2E6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    _syncComplete ? Icons.check_circle : Icons.sync,
                    color: _green,
                    size: 9,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    _syncComplete ? 'Synced' : 'Sync pending',
                    style: const TextStyle(
                      color: _green,
                      fontSize: 6,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              key: const ValueKey('moreNotifications'),
              onPressed: () => _showMessage('You are all caught up.'),
              icon: const Icon(Icons.notifications_none, size: 17),
              color: _ink,
              tooltip: 'Notifications',
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<_MenuItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 5),
          child: Text(
            title,
            style: const TextStyle(
              color: _muted,
              fontSize: 6,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: _border),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              for (var index = 0; index < items.length; index++) ...[
                _buildRow(items[index]),
                if (index != items.length - 1)
                  const Divider(
                    height: 1,
                    thickness: 0.5,
                    indent: 11,
                    endIndent: 11,
                    color: Color(0xFFE9E9E7),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRow(_MenuItem item) {
    final color = item.isDestructive ? const Color(0xFFCC2020) : _ink;
    final badge = item.action == _MenuAction.approvals
        ? '$_pendingApprovalCount Pending'
        : item.badge;
    return InkWell(
      key: ValueKey('moreMenu${item.action.name}'),
      onTap: () => _openItem(item.action),
      borderRadius: BorderRadius.circular(7),
      child: SizedBox(
        height: 39,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              Icon(
                item.icon,
                size: 13,
                color: item.isDestructive ? color : _green,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 8,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (badge != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: item.badgeColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      color: item.badgeTextColor,
                      fontSize: 6,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Icon(
                Icons.chevron_right,
                size: 12,
                color: item.isDestructive ? color : const Color(0xFF66727A),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _MenuAction {
  inventory,
  closing,
  customers,
  rates,
  approvals,
  staff,
  openingBalances,
  auditLog,
  reports,
  language,
  sync,
  logout,
}

class _MenuItem {
  const _MenuItem({
    required this.title,
    required this.icon,
    required this.action,
    this.badge,
    this.badgeColor = const Color(0xFFDCE9FF),
    this.badgeTextColor = const Color(0xFF2457A6),
    this.isDestructive = false,
  });

  final String title;
  final IconData icon;
  final String? badge;
  final Color badgeColor;
  final Color badgeTextColor;
  final _MenuAction action;
  final bool isDestructive;
}

class _OpeningBalanceRow extends StatelessWidget {
  const _OpeningBalanceRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _MoreMenuDotPainter extends CustomPainter {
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
