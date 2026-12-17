import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../navigation/presentation/dairy_bottom_navigation.dart';
import '../../production/presentation/production_screen.dart';
import '../../khata/presentation/khata_hub_screen.dart';
import '../../more/presentation/more_menu_screen.dart';
import '../domain/collection_log_entry.dart';

class TodayCollectionLogScreen extends StatefulWidget {
  const TodayCollectionLogScreen({
    super.key,
    required this.records,
    required this.totalCount,
    required this.morningCount,
    required this.eveningCount,
    this.initialSession = 'Morning',
  });

  final List<CollectionLogEntry> records;
  final int totalCount;
  final int morningCount;
  final int eveningCount;
  final String initialSession;

  @override
  State<TodayCollectionLogScreen> createState() =>
      _TodayCollectionLogScreenState();
}

class _TodayCollectionLogScreenState extends State<TodayCollectionLogScreen> {
  static const _green = Color(0xFF2E6B50);
  static const _ink = Color(0xFF202326);
  static const _muted = Color(0xFF596169);
  static const _border = Color(0xFFDCE1DE);

  final _searchController = TextEditingController();
  String _selectedFilter = 'All';
  late String _selectedSession;
  late final List<CollectionLogEntry> _records;

  @override
  void initState() {
    super.initState();
    _selectedSession = widget.initialSession;
    _records = List.of(widget.records);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CollectionLogEntry> get _visibleRecords {
    final query = _searchController.text.trim().toLowerCase();
    return _records.where((entry) {
      final matchesSession = entry.session == _selectedSession;
      final matchesFilter = switch (_selectedFilter) {
        'Cow' => entry.animal == 'Cow',
        'Buffalo' => entry.animal == 'Buffalo',
        'Unsynced' => entry.status == 'Offline' || entry.status == 'Unsynced',
        _ => true,
      };
      final matchesSearch =
          query.isEmpty ||
          entry.farmer.toLowerCase().contains(query) ||
          entry.animal.toLowerCase().contains(query) ||
          entry.detail.toLowerCase().contains(query);
      return matchesSession && matchesFilter && matchesSearch;
    }).toList();
  }

  double get _milkTotal => _selectedSession == 'Morning' ? 394.5 : 248.0;
  double get _rejectedTotal => _selectedSession == 'Morning' ? 3.0 : 1.5;
  int get _payableTotal => _selectedSession == 'Morning' ? 19660 : 12480;

  void _openSession(String session) {
    if (session == _selectedSession) return;
    if (session == 'Evening') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => TodayCollectionLogScreen(
            records: List.unmodifiable(_records),
            totalCount: widget.totalCount,
            morningCount: widget.morningCount,
            eveningCount: widget.eveningCount,
            initialSession: 'Evening',
          ),
        ),
      );
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _selectedSession = session;
        _selectedFilter = 'All';
        _searchController.clear();
      });
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _selectBottomTab(DairyNavigationTab tab) {
    if (tab == DairyNavigationTab.home) {
      _goHome();
    } else if (tab == DairyNavigationTab.collect) {
      _goToFarmers();
    } else if (tab == DairyNavigationTab.produce) {
      ScaffoldMessenger.of(context).clearSnackBars();
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ProductionScreen(
            onHome: _goHome,
            onCollect: () {
              Navigator.of(context).popUntil(
                (route) => route.isFirst || route.settings.name == '/farmers',
              );
            },
          ),
        ),
      );
    } else if (tab == DairyNavigationTab.khata) {
      _openKhataHub();
    } else if (tab == DairyNavigationTab.more) {
      _openMoreMenu();
    } else {
      _showMessage('${tab.label} is not connected yet.');
    }
  }

  void _openKhataHub() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => KhataHubScreen(
          onNavigate: (tab) {
            final navigator = Navigator.of(context);
            if (tab == DairyNavigationTab.khata) return;
            if (tab == DairyNavigationTab.home) {
              navigator.pop();
              _goHome();
            } else if (tab == DairyNavigationTab.collect) {
              navigator.popUntil(
                (route) => route.isFirst || route.settings.name == '/farmers',
              );
            } else if (tab == DairyNavigationTab.produce) {
              navigator.pop();
              navigator.push(
                MaterialPageRoute<void>(
                  builder: (_) => ProductionScreen(
                    onHome: _goHome,
                    onCollect: _goToFarmers,
                  ),
                ),
              );
            } else if (tab == DairyNavigationTab.more) {
              navigator.pop();
              _openMoreMenu();
            } else {
              navigator.pop();
              _showMessage('${tab.label} is not connected yet.');
            }
          },
        ),
      ),
    );
  }

  void _openMoreMenu() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MoreMenuScreen(
          onNavigate: (tab) {
            if (tab == DairyNavigationTab.more) return;
            Navigator.of(context).pop();
            _selectBottomTab(tab);
          },
        ),
      ),
    );
  }

  void _goHome() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.popUntil((route) => route.isFirst);
    } else {
      _showMessage('Home is available from the dashboard.');
    }
  }

  void _goToFarmers() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      _showMessage('Farmers are available from the Collect screen.');
    }
  }

  Future<void> _reverseEntry(CollectionLogEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reverse Entry?'),
        content: Text('Reverse the collection entry for ${entry.farmer}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reverse'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    _showMessage('Entry reversal requires a connected collection service.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      body: SafeArea(
        child: CustomPaint(
          painter: _TodayLogDotPainter(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final panelHeight = math.min(constraints.maxHeight - 80, 640.0);
              final panelWidth = math.min(constraints.maxWidth - 44, 440.0);
              return Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 20,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '${_selectedSession == 'Morning' ? '08' : '09'} · Collect — Today Log (${_selectedSession == 'Morning' ? 'Morning' : 'Evening'})',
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
          Expanded(
            child: Column(
              children: [
                _buildMainTabs(),
                _buildSessionTabs(),
                _buildSummary(),
                _buildSearch(),
                _buildFilters(),
                Expanded(child: _buildEntries()),
              ],
            ),
          ),
          DairyBottomNavigation(
            selectedTab: DairyNavigationTab.collect,
            onSelected: _selectBottomTab,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 48,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: const BoxDecoration(
                color: Color(0xFFBDEDD9),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.water_drop, size: 14, color: _green),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Farmers & Collect',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Material(
              color: _green,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: _goToFarmers,
                customBorder: const CircleBorder(),
                child: const SizedBox(
                  width: 32,
                  height: 32,
                  child: Icon(Icons.add, color: Colors.white, size: 20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(11, 8, 11, 0),
      child: Container(
        height: 34,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: const Color(0xFFE9E7E7),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            _MainTab(label: 'Farmers', selected: false, onTap: _goToFarmers),
            _MainTab(
              label: 'Today Log (${widget.totalCount})',
              selected: true,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(11, 8, 11, 0),
      child: Container(
        height: 29,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: const Color(0xFFE9E7E7),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            _SessionTab(
              label: 'Morning (${widget.morningCount})',
              selected: _selectedSession == 'Morning',
              onTap: () => _openSession('Morning'),
            ),
            _SessionTab(
              label: 'Evening (${widget.eveningCount})',
              selected: _selectedSession == 'Evening',
              onTap: () => _openSession('Evening'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(11, 8, 11, 0),
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: _border),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          children: [
            Expanded(
              child: _SummaryMetric(
                label: '$_selectedSession Milk',
                value: '${_milkTotal.toStringAsFixed(1)} L',
                color: _ink,
              ),
            ),
            Expanded(
              child: _SummaryMetric(
                label: 'Rejected',
                value: '${_rejectedTotal.toStringAsFixed(1)} L',
                color: const Color(0xFFD52E2E),
              ),
            ),
            Expanded(
              child: _SummaryMetric(
                label: 'Payable',
                value: '₹ ${_formatCurrency(_payableTotal)}',
                color: _ink,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(11, 8, 11, 0),
      child: SizedBox(
        height: 36,
        child: TextField(
          key: const ValueKey('todayLogSearchField'),
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search ${_selectedSession.toLowerCase()} entry...',
            hintStyle: const TextStyle(color: _muted, fontSize: 9),
            prefixIcon: const Icon(Icons.search, size: 15, color: _ink),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 32,
              minHeight: 34,
            ),
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close, size: 13),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 28,
                      height: 28,
                    ),
                  ),
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: const BorderSide(color: _border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: const BorderSide(color: _border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: const BorderSide(color: _green),
            ),
          ),
          style: const TextStyle(color: _ink, fontSize: 10),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    const filters = ['All', 'Cow', 'Buffalo', 'Unsynced'];
    return SizedBox(
      height: 40,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(11, 7, 11, 0),
        child: Row(
          children: [
            for (var index = 0; index < filters.length; index++) ...[
              _LogFilterChip(
                label: filters[index],
                selected: _selectedFilter == filters[index],
                onTap: () => setState(() => _selectedFilter = filters[index]),
              ),
              if (index != filters.length - 1) const SizedBox(width: 6),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEntries() {
    final entries = _visibleRecords;
    if (entries.isEmpty) {
      return const Center(
        child: Text(
          'No collection entries found.',
          style: TextStyle(color: _muted, fontSize: 11),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(11, 1, 11, 10),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 7),
      itemBuilder: (context, index) {
        final entry = entries[index];
        return _CollectionLogCard(
          entry: entry,
          onReverse: entry.status == 'Reverse'
              ? () => _reverseEntry(entry)
              : null,
        );
      },
    );
  }
}

class _MainTab extends StatelessWidget {
  const _MainTab({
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: selected
                  ? _TodayCollectionLogScreenState._ink
                  : const Color(0xFF132D49),
              fontSize: 8,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _SessionTab extends StatelessWidget {
  const _SessionTab({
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
        borderRadius: BorderRadius.circular(16),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFB4EBD5) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: selected
                  ? _TodayCollectionLogScreenState._ink
                  : const Color(0xFF132D49),
              fontSize: 8,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: _TodayCollectionLogScreenState._muted,
            fontSize: 7,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _LogFilterChip extends StatelessWidget {
  const _LogFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? _TodayCollectionLogScreenState._green : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 25,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 11),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected
                  ? _TodayCollectionLogScreenState._green
                  : _TodayCollectionLogScreenState._border,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? Colors.white
                  : _TodayCollectionLogScreenState._ink,
              fontSize: 8,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _CollectionLogCard extends StatelessWidget {
  const _CollectionLogCard({required this.entry, required this.onReverse});

  final CollectionLogEntry entry;
  final VoidCallback? onReverse;

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (entry.status) {
      'Synced' => const Color(0xFFB4EED5),
      'Offline' => const Color(0xFFDCE8FF),
      _ => Colors.transparent,
    };
    final statusTextColor = switch (entry.status) {
      'Synced' => const Color(0xFF196B4A),
      'Offline' => const Color(0xFF2456A9),
      _ => const Color(0xFFD52E2E),
    };

    return Container(
      height: 64,
      padding: const EdgeInsets.fromLTRB(11, 8, 9, 7),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _TodayCollectionLogScreenState._border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.farmer,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _TodayCollectionLogScreenState._ink,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  entry.detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _TodayCollectionLogScreenState._muted,
                    fontSize: 8,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹ ${_formatCurrency(entry.payable)}',
                style: const TextStyle(
                  color: _TodayCollectionLogScreenState._ink,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (onReverse != null)
                GestureDetector(
                  onTap: onReverse,
                  child: const Text(
                    'Reverse',
                    style: TextStyle(
                      color: Color(0xFFD52E2E),
                      fontSize: 8,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    entry.status,
                    style: TextStyle(
                      color: statusTextColor,
                      fontSize: 7,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

String _formatCurrency(int amount) {
  final digits = amount.toString();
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

class _TodayLogDotPainter extends CustomPainter {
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
