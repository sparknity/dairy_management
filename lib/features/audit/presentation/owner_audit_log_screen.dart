import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class OwnerAuditLogScreen extends StatefulWidget {
  const OwnerAuditLogScreen({super.key});

  @override
  State<OwnerAuditLogScreen> createState() => _OwnerAuditLogScreenState();
}

class _OwnerAuditLogScreenState extends State<OwnerAuditLogScreen> {
  static const _green = Color(0xFF0F5B43);
  static const _ink = Color(0xFF17212B);
  static const _muted = Color(0xFF59656E);
  static const _border = Color(0xFFDCE1DE);
  static const _filters = ['All', 'Reversals', 'Rates', 'Unlocks', 'Stock'];

  final _searchController = TextEditingController();
  final List<_AuditEntry> _entries = const [
    _AuditEntry(
      category: 'Stock',
      badge: 'Wastage Approved',
      time: 'Today, 11:20 AM',
      title: 'Paneer -1.5 kg approved by Rajesh (Owner)',
      detail: 'Cooling tray spoilage reported by Anand',
      badgeColor: Color(0xFFFFDCD7),
      badgeTextColor: Color(0xFFB3261E),
    ),
    _AuditEntry(
      category: 'Reversals',
      badge: 'Collection Reversed',
      time: 'Today, 09:40 AM',
      title: 'Kisan Kale 8.0 L Cow marked Reversed',
      detail: 'Reason: Wrong shift entered',
      badgeColor: Color(0xFFDCE9FF),
      badgeTextColor: Color(0xFF2457A6),
    ),
    _AuditEntry(
      category: 'Rates',
      badge: 'Rate Updated',
      time: 'Yesterday, 8:00 PM',
      title: 'Buffalo Milk: ₹ 56.00 → ₹ 58.40 / L',
      detail: 'By Rajesh • Effective from 11 Dec',
      badgeColor: Color(0xFFC9F4E2),
      badgeTextColor: _green,
    ),
    _AuditEntry(
      category: 'Unlocks',
      badge: 'Day Unlocked',
      time: '09 Dec, 9:15 PM',
      title: '08 Dec reopened by Rajesh',
      detail: 'Reason: Late evening paneer batch entry',
      badgeColor: Color(0xFFD6E9DF),
      badgeTextColor: Color(0xFF47765E),
    ),
  ];

  String _selectedFilter = 'All';
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_AuditEntry> get _visibleEntries {
    final query = _searchQuery.trim().toLowerCase();
    return _entries.where((entry) {
      final matchesFilter =
          _selectedFilter == 'All' || entry.category == _selectedFilter;
      final searchable =
          '${entry.category} ${entry.badge} ${entry.time} ${entry.title} ${entry.detail}'
              .toLowerCase();
      return matchesFilter && (query.isEmpty || searchable.contains(query));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      body: SafeArea(
        child: CustomPaint(
          painter: const _AuditDotPainter(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final panelWidth = math.min(constraints.maxWidth - 40, 440.0);
              final panelHeight = math.min(constraints.maxHeight - 48, 900.0);
              return Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(
                      height: 22,
                      child: Padding(
                        padding: EdgeInsets.only(left: 4),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '31 · Owner Audit Log',
                            style: TextStyle(
                              color: Color(0xFFA8AFAC),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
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
        border: Border.all(color: _border, width: 1.2),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        children: [
          _buildHeader(),
          const Divider(height: 1, color: Color(0xFFE9E9E6)),
          _buildFilters(),
          _buildSearchField(),
          Expanded(
            child: _visibleEntries.isEmpty
                ? const Center(
                    child: Text(
                      'No audit entries found.',
                      style: TextStyle(color: _muted, fontSize: 11),
                    ),
                  )
                : ListView.separated(
                    key: const ValueKey('auditEntryList'),
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                    itemCount: _visibleEntries.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) =>
                        _buildEntryCard(_visibleEntries[index], index),
                  ),
          ),
          const Divider(height: 1, color: Color(0xFFE9E9E6)),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 13),
            child: Text(
              'Immutable trail — posted entries are never deleted',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 50,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(7, 4, 10, 4),
        child: Row(
          children: [
            IconButton(
              key: const ValueKey('ownerAuditBack'),
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back, size: 17),
              color: _ink,
              tooltip: 'Back',
              visualDensity: VisualDensity.compact,
            ),
            const Expanded(
              child: Text(
                'Owner Audit Log',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFC9F4E2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shield, color: _green, size: 10),
                  SizedBox(width: 4),
                  Text(
                    'Owner Only',
                    style: TextStyle(
                      color: _green,
                      fontSize: 8,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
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
        key: const ValueKey('auditFilterList'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 5),
        itemCount: _filters.length,
        separatorBuilder: (context, index) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final selected = filter == _selectedFilter;
          return ChoiceChip(
            key: ValueKey('auditFilter$filter'),
            label: Text(filter),
            selected: selected,
            onSelected: (_) => setState(() => _selectedFilter = filter),
            showCheckmark: false,
            labelStyle: TextStyle(
              color: selected ? Colors.white : _ink,
              fontSize: 8,
              fontWeight: FontWeight.w500,
            ),
            backgroundColor: Colors.white,
            selectedColor: _green,
            side: BorderSide(color: selected ? _green : _border),
            shape: const StadiumBorder(),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: const EdgeInsets.symmetric(horizontal: 5),
          );
        },
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 3, 12, 2),
      child: SizedBox(
        height: 37,
        child: TextField(
          key: const ValueKey('auditSearchField'),
          controller: _searchController,
          onChanged: (value) => setState(() => _searchQuery = value),
          decoration: InputDecoration(
            hintText: 'Search farmer, item or user...',
            hintStyle: const TextStyle(color: _muted, fontSize: 10),
            prefixIcon: const Icon(Icons.search, color: _ink, size: 16),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 34,
              minHeight: 34,
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
            filled: true,
            fillColor: Colors.white,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(22),
              borderSide: const BorderSide(color: _border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(22),
              borderSide: const BorderSide(color: _green),
            ),
          ),
          style: const TextStyle(color: _ink, fontSize: 10),
        ),
      ),
    );
  }

  Widget _buildEntryCard(_AuditEntry entry, int index) {
    return Container(
      key: ValueKey('auditEntry${entry.category}'),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: entry.badgeColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    entry.badge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: entry.badgeTextColor,
                      fontSize: 7,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                entry.time,
                textAlign: TextAlign.right,
                style: const TextStyle(color: _ink, fontSize: 8),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            entry.title,
            style: const TextStyle(
              color: _ink,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            entry.detail,
            style: const TextStyle(color: _muted, fontSize: 9),
          ),
        ],
      ),
    );
  }
}

class _AuditEntry {
  const _AuditEntry({
    required this.category,
    required this.badge,
    required this.time,
    required this.title,
    required this.detail,
    required this.badgeColor,
    required this.badgeTextColor,
  });

  final String category;
  final String badge;
  final String time;
  final String title;
  final String detail;
  final Color badgeColor;
  final Color badgeTextColor;
}

class _AuditDotPainter extends CustomPainter {
  const _AuditDotPainter();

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
