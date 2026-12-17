import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../navigation/presentation/dairy_bottom_navigation.dart';
import '../domain/collection_log_entry.dart';
import 'farmer_form_screen.dart';
import 'quick_collect_sheet.dart';
import 'today_collection_log_screen.dart';
import '../../production/presentation/production_screen.dart';
import '../../khata/presentation/khata_hub_screen.dart';
import '../../more/presentation/more_menu_screen.dart';

class FarmersCollectScreen extends StatefulWidget {
  const FarmersCollectScreen({super.key, required this.dairyName});

  final String dairyName;

  @override
  State<FarmersCollectScreen> createState() => _FarmersCollectScreenState();
}

class _FarmersCollectScreenState extends State<FarmersCollectScreen> {
  static const _green = Color(0xFF2E6B50);
  static const _ink = Color(0xFF202326);
  static const _muted = Color(0xFF596169);
  static const _border = Color(0xFFDCE1DE);

  final _searchController = TextEditingController();
  final List<_Farmer> _farmers = [
    _Farmer(
      code: '#F-112',
      mobile: '98221 44201',
      name: 'Ramesh Kulkarni',
      animal: 'Buffalo',
      village: 'Khed',
      balanceDue: 8420,
      status: 'Pending',
    ),
    _Farmer(
      code: '#F-113',
      mobile: '98221 44302',
      name: 'Sunita Pawar',
      animal: 'Cow',
      village: 'Alandi',
      balanceDue: 6150,
      status: 'Active',
    ),
    _Farmer(
      code: '#F-114',
      mobile: '98221 44403',
      name: 'Vitthal More',
      animal: 'Cow',
      village: 'Chakan',
      balanceDue: 0,
      status: 'Active',
    ),
  ];
  final List<CollectionLogEntry> _entries = [
    const CollectionLogEntry(
      farmer: 'Suresh Jadhav',
      animal: 'Buffalo',
      detail: 'Buffalo • 12.5 L • 06:45 AM',
      session: 'Morning',
      payable: 730,
      status: 'Synced',
    ),
    const CollectionLogEntry(
      farmer: 'Ramesh Kulkarni',
      animal: 'Cow',
      detail: 'Cow • 18.0 L • Duplicate',
      session: 'Morning',
      payable: 684,
      status: 'Offline',
    ),
    const CollectionLogEntry(
      farmer: 'Kisan Kale',
      animal: 'Buffalo',
      detail: 'Buffalo • 8.0 L + 2.0 L Sour',
      session: 'Morning',
      payable: 467,
      status: 'Reverse',
    ),
    const CollectionLogEntry(
      farmer: 'Sunita Pawar',
      animal: 'Cow',
      detail: 'Cow • 14.0 L • 05:45 PM',
      session: 'Evening',
      payable: 532,
      status: 'Synced',
    ),
    const CollectionLogEntry(
      farmer: 'Vitthal More',
      animal: 'Buffalo',
      detail: 'Buffalo • 10.5 L • 06:20 PM',
      session: 'Evening',
      payable: 613,
      status: 'Offline',
    ),
    const CollectionLogEntry(
      farmer: 'Prakash Shinde',
      animal: 'Cow',
      detail: 'Cow • 9.0 L + 1.5 L Sour',
      session: 'Evening',
      payable: 342,
      status: 'Reverse',
    ),
  ];

  String _selectedFilter = 'All';
  String _collectionSession = 'Morning';
  int _todayLogCount = 42;
  int _morningCount = 24;
  int _eveningCount = 18;
  int _nextFarmerCode = 115;
  bool _quickCollectOpen = false;
  bool _qualityCheckOpen = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_Farmer> get _visibleFarmers {
    final query = _searchController.text.trim().toLowerCase();
    return _farmers.where((farmer) {
      final matchesFilter = switch (_selectedFilter) {
        'Pending' => farmer.status == 'Pending',
        'Cow' => farmer.animal == 'Cow' || farmer.animal == 'Both',
        'Buffalo' => farmer.animal == 'Buffalo' || farmer.animal == 'Both',
        _ => true,
      };
      final matchesSearch =
          query.isEmpty ||
          farmer.name.toLowerCase().contains(query) ||
          farmer.village.toLowerCase().contains(query) ||
          farmer.animal.toLowerCase().contains(query);
      return matchesFilter && matchesSearch;
    }).toList();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openFarmerForm({_Farmer? farmer}) async {
    ScaffoldMessenger.of(context).clearSnackBars();
    final initialData = farmer == null
        ? null
        : FarmerFormData(
            code: farmer.code,
            mobile: farmer.mobile,
            name: farmer.name,
            village: farmer.village,
            milkType: farmer.animal,
            openingBalance: farmer.openingBalance,
            balanceType: farmer.balanceType,
            upiId: farmer.upiId,
            isActive: farmer.isActive,
          );
    final data = await Navigator.of(context).push<FarmerFormData>(
      MaterialPageRoute(
        builder: (_) => FarmerFormScreen(
          farmerCode: '#F-$_nextFarmerCode',
          initialData: initialData,
        ),
      ),
    );

    if (!mounted || data == null) return;
    setState(() {
      if (farmer == null) {
        _nextFarmerCode++;
        _farmers.add(
          _Farmer(
            code: data.code,
            mobile: data.mobile,
            name: data.name,
            animal: data.milkType,
            village: data.village,
            openingBalance: data.openingBalance,
            balanceType: data.balanceType,
            balanceDue: data.balanceType == 'Payable' ? data.openingBalance : 0,
            upiId: data.upiId,
            isActive: data.isActive,
            status: data.balanceType == 'Payable' && data.openingBalance > 0
                ? 'Pending'
                : 'Active',
          ),
        );
      } else {
        farmer
          ..code = data.code
          ..mobile = data.mobile
          ..name = data.name
          ..animal = data.milkType
          ..village = data.village
          ..openingBalance = data.openingBalance
          ..balanceType = data.balanceType
          ..balanceDue = data.balanceType == 'Payable' ? data.openingBalance : 0
          ..upiId = data.upiId
          ..isActive = data.isActive
          ..status = data.balanceType == 'Payable' && data.openingBalance > 0
              ? 'Pending'
              : 'Active';
      }
      _selectedFilter = 'All';
      _searchController.clear();
    });
    _showMessage(farmer == null ? 'Farmer added.' : 'Farmer updated.');
  }

  Future<void> _collectFrom(_Farmer farmer) async {
    setState(() => _quickCollectOpen = true);
    QuickCollectionResult? result;
    try {
      result = await showModalBottomSheet<QuickCollectionResult>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.transparent,
        builder: (context) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: QuickCollectSheet(
            farmerName: farmer.name,
            animal: farmer.animal,
            session: _collectionSession,
            rate: farmer.animal == 'Cow' ? 38.0 : 58.4,
            onQualityScreenChanged: (isOpen) {
              if (mounted) setState(() => _qualityCheckOpen = isOpen);
            },
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _quickCollectOpen = false;
          _qualityCheckOpen = false;
        });
      }
    }

    final savedResult = result;
    if (!mounted || savedResult == null) return;
    final quantity = savedResult.quantity;
    final timestamp = DateTime.now();
    final time = TimeOfDay.fromDateTime(timestamp).format(context);
    setState(() {
      farmer.collectedToday += quantity;
      _collectionSession = savedResult.session;
      _entries.insert(
        0,
        CollectionLogEntry(
          farmer: farmer.name,
          animal: farmer.animal,
          detail: '${farmer.animal} • ${quantity.toStringAsFixed(1)} L • $time',
          session: savedResult.session,
          payable: savedResult.amount.round(),
          status: 'Unsynced',
        ),
      );
      _todayLogCount++;
      if (savedResult.session == 'Morning') {
        _morningCount++;
      } else {
        _eveningCount++;
      }
    });
    _showMessage('${quantity.toStringAsFixed(1)} L recorded for this session.');
    if (savedResult.saveAndNext && _farmers.isNotEmpty) {
      final currentIndex = _farmers.indexOf(farmer);
      final nextFarmer = _farmers[(currentIndex + 1) % _farmers.length];
      await _collectFrom(nextFarmer);
    }
  }

  void _showKhata(_Farmer farmer) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${farmer.name} · Khata'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${farmer.animal} · Village ${farmer.village}'),
            const SizedBox(height: 12),
            Text(
              farmer.balanceType == 'Advance'
                  ? 'Advance Balance'
                  : 'Balance Due',
            ),
            Text(
              '₹ ${_formatCurrency(farmer.balanceType == 'Advance' ? farmer.openingBalance : farmer.balanceDue)}',
              style: const TextStyle(
                color: _green,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Today collected: ${farmer.collectedToday.toStringAsFixed(1)} L',
            ),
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

  void _selectBottomTab(DairyNavigationTab tab) {
    if (tab == DairyNavigationTab.home) {
      final navigator = Navigator.of(context);
      if (navigator.canPop()) {
        navigator.popUntil((route) => route.isFirst);
      } else {
        _showMessage('Home is available from the dashboard.');
      }
    } else if (tab == DairyNavigationTab.khata) {
      _openKhataHub();
    } else if (tab == DairyNavigationTab.more) {
      _openMoreMenu();
    } else if (tab == DairyNavigationTab.produce) {
      ScaffoldMessenger.of(context).clearSnackBars();
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ProductionScreen(
            onHome: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
            onCollect: () => Navigator.of(context).pop(),
          ),
        ),
      );
    } else if (tab != DairyNavigationTab.collect) {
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
              navigator.popUntil((route) => route.isFirst);
            } else if (tab == DairyNavigationTab.collect) {
              navigator.pop();
            } else if (tab == DairyNavigationTab.produce) {
              navigator.pop();
              navigator.push(
                MaterialPageRoute<void>(
                  builder: (_) => ProductionScreen(
                    onHome: () =>
                        Navigator.of(context)
                            .popUntil((route) => route.isFirst),
                    onCollect: () => Navigator.of(context).pop(),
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

  void _openTodayLog() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TodayCollectionLogScreen(
          records: List.unmodifiable(_entries),
          totalCount: _todayLogCount,
          morningCount: _morningCount,
          eveningCount: _eveningCount,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _CollectionDotPainter(),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final panelHeight = math.min(
                    constraints.maxHeight - 80,
                    640.0,
                  );
                  final panelWidth = math.min(constraints.maxWidth - 12, 440.0);
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(6, 18, 6, 18),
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
                                '07 · Collect — Farmers List',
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
            if (_quickCollectOpen)
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
                  child: const ColoredBox(color: Color(0x66000000)),
                ),
              ),
            if (_quickCollectOpen)
              Positioned(
                top: 18,
                left: 16,
                child: IgnorePointer(
                  child: Text(
                    _qualityCheckOpen
                        ? '11 · Quality (FAT/SNF) & Reject'
                        : '10 · Quick Collect Sheet',
                    style: TextStyle(
                      color: Color(0xFFA8AFAC),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
          ],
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
                _buildSegmentedTabs(),
                _buildSearch(),
                _buildFilters(),
                Expanded(child: _buildFarmersList()),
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
            Expanded(
              child: const Text(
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
                onTap: () => _openFarmerForm(),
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

  Widget _buildSegmentedTabs() {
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
            _SegmentTab(label: 'Farmers', selected: true, onTap: () {}),
            _SegmentTab(
              label: 'Today Log ($_todayLogCount)',
              selected: false,
              onTap: _openTodayLog,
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
          key: const ValueKey('farmerSearchField'),
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search farmer...',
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
    const filters = ['All', 'Pending', 'Cow', 'Buffalo'];
    return SizedBox(
      height: 40,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(11, 7, 11, 0),
        child: Row(
          children: [
            for (var index = 0; index < filters.length; index++) ...[
              _FilterChip(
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

  Widget _buildFarmersList() {
    final farmers = _visibleFarmers;
    if (farmers.isEmpty) {
      return const Center(
        child: Text(
          'No farmers match your search.',
          style: TextStyle(color: _muted, fontSize: 11),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(11, 2, 11, 10),
      itemCount: farmers.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final farmer = farmers[index];
        return _FarmerCard(
          farmer: farmer,
          onCollect: () => _collectFrom(farmer),
          onViewKhata: () => _showKhata(farmer),
          onEdit: () => _openFarmerForm(farmer: farmer),
        );
      },
    );
  }
}

class _Farmer {
  _Farmer({
    this.code = '',
    this.mobile = '',
    required this.name,
    required this.animal,
    required this.village,
    required this.balanceDue,
    required this.status,
    double? openingBalance,
    this.balanceType = 'Payable',
    this.upiId = '',
    this.isActive = true,
  }) : openingBalance = openingBalance ?? balanceDue;

  String code;
  String mobile;
  String name;
  String animal;
  String village;
  double balanceDue;
  double openingBalance;
  String balanceType;
  String upiId;
  bool isActive;
  String status;
  double collectedToday = 0;
}

class _SegmentTab extends StatelessWidget {
  const _SegmentTab({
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
                  ? _FarmersCollectScreenState._ink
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

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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
      color: selected ? _FarmersCollectScreenState._green : Colors.white,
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
                  ? _FarmersCollectScreenState._green
                  : _FarmersCollectScreenState._border,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : _FarmersCollectScreenState._ink,
              fontSize: 8,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _FarmerCard extends StatelessWidget {
  const _FarmerCard({
    required this.farmer,
    required this.onCollect,
    required this.onViewKhata,
    required this.onEdit,
  });

  final _Farmer farmer;
  final VoidCallback onCollect;
  final VoidCallback onViewKhata;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final isPending = farmer.status == 'Pending';
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 9, 10, 9),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _FarmersCollectScreenState._border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  farmer.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _FarmersCollectScreenState._ink,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 14),
                color: _FarmersCollectScreenState._muted,
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 25,
                  height: 25,
                ),
                tooltip: 'Edit farmer',
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: !farmer.isActive
                      ? const Color(0xFFE7E9E8)
                      : isPending
                      ? const Color(0xFFFFDCD8)
                      : const Color(0xFFB5F0D5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  farmer.isActive ? farmer.status : 'Inactive',
                  style: TextStyle(
                    color: !farmer.isActive
                        ? _FarmersCollectScreenState._muted
                        : isPending
                        ? const Color(0xFFB9342F)
                        : const Color(0xFF196B4A),
                    fontSize: 7,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            '${farmer.animal} • Village ${farmer.village}',
            style: const TextStyle(
              color: _FarmersCollectScreenState._muted,
              fontSize: 9,
            ),
          ),
          const SizedBox(height: 7),
          const Divider(height: 1, color: Color(0xFFE8EBE8)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      farmer.balanceType == 'Advance'
                          ? 'Advance'
                          : 'Balance Due',
                      style: const TextStyle(
                        color: _FarmersCollectScreenState._muted,
                        fontSize: 7,
                      ),
                    ),
                    Text(
                      '₹ ${_formatCurrency(farmer.balanceType == 'Advance' ? farmer.openingBalance : farmer.balanceDue)}',
                      style: const TextStyle(
                        color: _FarmersCollectScreenState._ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 32,
                child: !farmer.isActive
                    ? OutlinedButton(
                        onPressed: null,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _FarmersCollectScreenState._muted,
                          padding: const EdgeInsets.symmetric(horizontal: 13),
                          shape: const StadiumBorder(),
                        ),
                        child: const Text(
                          'Inactive',
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    : farmer.balanceDue == 0
                    ? OutlinedButton(
                        onPressed: onViewKhata,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _FarmersCollectScreenState._green,
                          side: const BorderSide(
                            color: _FarmersCollectScreenState._green,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 13),
                          shape: const StadiumBorder(),
                        ),
                        child: const Text(
                          'View Khata',
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    : ElevatedButton(
                        onPressed: onCollect,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _FarmersCollectScreenState._green,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          shape: const StadiumBorder(),
                        ),
                        child: const Text(
                          'Collect',
                          style: TextStyle(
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

class _CollectionDotPainter extends CustomPainter {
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
