import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../collection/presentation/farmers_collect_screen.dart';
import '../../closing/presentation/daily_closing_screen.dart';
import '../../inventory/presentation/stock_inventory_screen.dart';
import '../../khata/presentation/khata_hub_screen.dart';
import '../../more/presentation/more_menu_screen.dart';
import '../../navigation/presentation/dairy_bottom_navigation.dart';
import '../../production/presentation/production_screen.dart';

class DairyHomeDashboardScreen extends StatefulWidget {
  const DairyHomeDashboardScreen({super.key, required this.dairyName});

  final String dairyName;

  @override
  State<DairyHomeDashboardScreen> createState() =>
      _DairyHomeDashboardScreenState();
}

class _DairyHomeDashboardScreenState extends State<DairyHomeDashboardScreen> {
  static const _green = Color(0xFF2E6B50);
  static const _ink = Color(0xFF202326);
  static const _muted = Color(0xFF596169);
  static const _purple = Color(0xFF887BFA);
  static const _border = Color(0xFFE0E4E1);

  bool _dayClosed = false;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _closeDay() async {
    if (_dayClosed) return;
    final confirmed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const DailyClosingScreen()),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _dayClosed = true);
    _showMessage('Day closed for this session; it has not been saved.');
  }

  Future<void> _showAllPayouts() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Pending Payouts',
                style: TextStyle(
                  color: _ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              for (final item in _payouts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    '${item.name} · ${item.detail}',
                    style: const TextStyle(color: _muted, fontSize: 13),
                  ),
                ),
              const Text(
                'Payout processing requires a connected account.',
                style: TextStyle(color: _muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _selectTab(DairyNavigationTab tab) {
    if (tab == DairyNavigationTab.collect) {
      _openCollect();
    } else if (tab == DairyNavigationTab.produce) {
      _openProduction();
    } else if (tab == DairyNavigationTab.khata) {
      _openKhata();
    } else if (tab == DairyNavigationTab.more) {
      _openMore();
    } else if (tab != DairyNavigationTab.home) {
      _showMessage('${tab.label} is not connected yet.');
    }
  }

  void _openCollect() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/farmers'),
        builder: (_) => FarmersCollectScreen(dairyName: widget.dairyName),
      ),
    );
  }

  void _openProduction() {
    ScaffoldMessenger.of(context).clearSnackBars();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductionScreen(
          onHome: () =>
              Navigator.of(context).popUntil((route) => route.isFirst),
          onCollect: _openCollect,
        ),
      ),
    );
  }

  void _openStockInventory() {
    ScaffoldMessenger.of(context).clearSnackBars();
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const StockInventoryScreen()),
    );
  }

  void _openKhata() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => KhataHubScreen(onNavigate: _navigateFromKhata),
      ),
    );
  }

  void _openMore() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MoreMenuScreen(onNavigate: _navigateFromMore),
      ),
    );
  }

  void _navigateFromMore(DairyNavigationTab tab) {
    if (tab == DairyNavigationTab.more) return;
    final navigator = Navigator.of(context);
    navigator.pop();
    if (tab == DairyNavigationTab.home) {
      navigator.popUntil((route) => route.isFirst);
    } else if (tab == DairyNavigationTab.collect) {
      _openCollect();
    } else if (tab == DairyNavigationTab.produce) {
      _openProduction();
    } else if (tab == DairyNavigationTab.khata) {
      _openKhata();
    }
  }

  void _navigateFromKhata(DairyNavigationTab tab) {
    if (tab == DairyNavigationTab.khata) return;
    final navigator = Navigator.of(context);
    navigator.pop();
    if (tab == DairyNavigationTab.home) {
      navigator.popUntil((route) => route.isFirst);
    } else if (tab == DairyNavigationTab.collect) {
      _openCollect();
    } else if (tab == DairyNavigationTab.produce) {
      _openProduction();
    } else if (tab == DairyNavigationTab.more) {
      _openMore();
    } else {
      _showMessage('${tab.label} is not connected yet.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      body: SafeArea(
        child: CustomPaint(
          painter: _DashboardDotPainter(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final panelHeight = math.min(constraints.maxHeight - 64, 720.0);
              final panelWidth = math.min(constraints.maxWidth - 64, 420.0);
              return Padding(
                padding: const EdgeInsets.fromLTRB(32, 18, 32, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(
                      height: 20,
                      child: Padding(
                        padding: EdgeInsets.only(left: 12),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '06 · Home Dashboard',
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
                        child: _buildDashboardPanel(),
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

  Widget _buildDashboardPanel() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFCFAF9),
        border: Border.all(color: _purple, width: 4),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        children: [
          _buildBrandHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Good Morning, Rajesh',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Friday, 11 December',
                    style: TextStyle(color: _muted, fontSize: 9),
                  ),
                  const SizedBox(height: 12),
                  _buildSummaryCards(),
                  const SizedBox(height: 13),
                  _buildQuickActions(),
                  const SizedBox(height: 12),
                  _buildMilkBalanceCard(),
                  const SizedBox(height: 12),
                  _buildPendingPayouts(),
                ],
              ),
            ),
          ),
          _buildBottomNavigation(),
        ],
      ),
    );
  }

  Widget _buildBrandHeader() {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE9E9E8))),
      ),
      child: Row(
        children: [
          Container(
            width: 25,
            height: 25,
            decoration: const BoxDecoration(
              color: Color(0xFFDDF3EA),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.water_drop, color: _green, size: 13),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              widget.dairyName.isEmpty ? 'Your Dairy' : widget.dairyName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _green,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2E9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.circle, size: 5, color: _green),
                SizedBox(width: 4),
                Text(
                  'Synced',
                  style: TextStyle(
                    color: _green,
                    fontSize: 7,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          IconButton(
            onPressed: () => _showMessage('No new notifications.'),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 25, height: 30),
            icon: const Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(Icons.notifications_none, size: 17, color: _ink),
                Positioned(
                  right: -1,
                  top: -1,
                  child: Icon(Icons.circle, size: 5, color: Color(0xFFE24B4B)),
                ),
              ],
            ),
            tooltip: 'Notifications',
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 1.95,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: const [
        _SummaryCard(label: 'Milk Received', value: '642.5 L'),
        _SummaryCard(label: 'Products Made', value: '66 kg'),
        _SummaryCard(
          label: 'Customer Due',
          value: '₹ 14,320',
          valueColor: _green,
        ),
        _SummaryCard(
          label: 'Farmer Pending',
          value: '₹ 42,800',
          valueColor: Color(0xFFE3433C),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        for (var index = 0; index < _quickActions.length; index++)
          Expanded(
            child: _QuickAction(
              action: _quickActions[index],
              selected: index == 0,
              onTap: index == 0
                  ? _openCollect
                  : index == 1
                  ? _openProduction
                  : index == 2
                  ? _openStockInventory
                  : index == 3
                  ? _openKhata
                  : () => _showMessage(
                      '${_quickActions[index].label} is not connected yet.',
                    ),
            ),
          ),
      ],
    );
  }

  Widget _buildMilkBalanceCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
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
              const Expanded(
                child: Text(
                  'Today’s Milk Balance',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCE8FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  '94.5% Used',
                  style: TextStyle(
                    color: Color(0xFF2756A7),
                    fontSize: 7,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          const Text(
            '607.5 / 642.5 L used',
            style: TextStyle(
              color: _ink,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          const ClipRRect(
            borderRadius: BorderRadius.all(Radius.circular(5)),
            child: LinearProgressIndicator(
              value: 0.945,
              minHeight: 7,
              backgroundColor: Color(0xFFE8E8E8),
              color: _green,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Expanded(
                child: Text(
                  '35 L closing stock',
                  style: TextStyle(color: _muted, fontSize: 9),
                ),
              ),
              SizedBox(
                height: 29,
                child: ElevatedButton(
                  onPressed: _closeDay,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    elevation: 0,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    _dayClosed ? 'Day Closed' : 'Close Day',
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPendingPayouts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Pending Payouts',
                style: TextStyle(
                  color: _ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: _showAllPayouts,
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF164C9F),
                padding: EdgeInsets.zero,
                minimumSize: const Size(40, 26),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'View All',
                style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        for (var index = 0; index < _payouts.length; index++) ...[
          _PayoutCard(
            payout: _payouts[index],
            onAction: () => _showMessage(
              '${_payouts[index].action} is not connected to a payment service.',
            ),
          ),
          if (index != _payouts.length - 1) const SizedBox(height: 6),
        ],
      ],
    );
  }

  Widget _buildBottomNavigation() {
    return DairyBottomNavigation(
      selectedTab: DairyNavigationTab.home,
      onSelected: _selectTab,
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    this.valueColor = _DairyHomeDashboardScreenState._ink,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 6, 8, 5),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _DairyHomeDashboardScreenState._border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: _DairyHomeDashboardScreenState._ink,
              fontSize: 8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: valueColor,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionData {
  const _QuickActionData(this.label, this.icon);

  final String label;
  final IconData icon;
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.action,
    required this.selected,
    required this.onTap,
  });

  final _QuickActionData action;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: selected
                  ? _DairyHomeDashboardScreenState._green
                  : Colors.white,
              shape: BoxShape.circle,
              border: selected
                  ? null
                  : Border.all(color: _DairyHomeDashboardScreenState._border),
            ),
            alignment: Alignment.center,
            child: Icon(
              action.icon,
              size: 16,
              color: selected ? Colors.white : const Color(0xFF15313B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            action.label,
            style: const TextStyle(
              color: _DairyHomeDashboardScreenState._ink,
              fontSize: 8,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _PayoutData {
  const _PayoutData({
    required this.name,
    required this.detail,
    required this.action,
    required this.customer,
  });

  final String name;
  final String detail;
  final String action;
  final bool customer;
}

class _PayoutCard extends StatelessWidget {
  const _PayoutCard({required this.payout, required this.onAction});

  final _PayoutData payout;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _DairyHomeDashboardScreenState._border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  payout.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _DairyHomeDashboardScreenState._ink,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  payout.detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _DairyHomeDashboardScreenState._muted,
                    fontSize: 8,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            height: 28,
            child: ElevatedButton(
              onPressed: onAction,
              style: ElevatedButton.styleFrom(
                backgroundColor: payout.customer
                    ? const Color(0xFFDDE8FF)
                    : _DairyHomeDashboardScreenState._green,
                foregroundColor: payout.customer
                    ? const Color(0xFF2456A9)
                    : Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: const StadiumBorder(),
              ),
              child: Text(
                payout.action,
                style: const TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const _quickActions = <_QuickActionData>[
  _QuickActionData('Collect', Icons.water_drop_outlined),
  _QuickActionData('Produce', Icons.inventory_2_outlined),
  _QuickActionData('Stock', Icons.storefront_outlined),
  _QuickActionData('Khata', Icons.account_balance_wallet_outlined),
];

const _payouts = <_PayoutData>[
  _PayoutData(
    name: 'Ramesh Kulkarni',
    detail: 'Farmer Payable • ₹ 8,420',
    action: 'Pay',
    customer: false,
  ),
  _PayoutData(
    name: 'Sunita Pawar',
    detail: 'Farmer Payable • ₹ 6,150',
    action: 'Pay',
    customer: false,
  ),
  _PayoutData(
    name: 'Hotel Annapurna',
    detail: 'Customer Due • ₹ 3,200',
    action: 'Receive',
    customer: true,
  ),
];

class _DashboardDotPainter extends CustomPainter {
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
