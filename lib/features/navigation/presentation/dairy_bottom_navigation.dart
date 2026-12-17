import 'package:material_ui/material_ui.dart';

enum DairyNavigationTab { home, collect, produce, khata, more }

extension DairyNavigationTabLabel on DairyNavigationTab {
  String get label => switch (this) {
    DairyNavigationTab.home => 'Home',
    DairyNavigationTab.collect => 'Collect',
    DairyNavigationTab.produce => 'Produce',
    DairyNavigationTab.khata => 'Khata',
    DairyNavigationTab.more => 'More',
  };

  IconData get icon => switch (this) {
    DairyNavigationTab.home => Icons.home_filled,
    DairyNavigationTab.collect => Icons.water_drop_outlined,
    DairyNavigationTab.produce => Icons.inventory_2_outlined,
    DairyNavigationTab.khata => Icons.account_balance_wallet_outlined,
    DairyNavigationTab.more => Icons.more_horiz,
  };
}

class DairyBottomNavigation extends StatelessWidget {
  const DairyBottomNavigation({
    super.key,
    required this.selectedTab,
    required this.onSelected,
  });

  final DairyNavigationTab selectedTab;
  final ValueChanged<DairyNavigationTab> onSelected;

  static const _green = Color(0xFF2E6B50);
  static const _ink = Color(0xFF202326);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 51,
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 2),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE9E9E8))),
      ),
      child: Row(
        children: [
          for (final tab in DairyNavigationTab.values)
            Expanded(
              child: InkWell(
                onTap: () => onSelected(tab),
                borderRadius: BorderRadius.circular(8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: tab == selectedTab ? 31 : 25,
                      height: 22,
                      decoration: tab == selectedTab
                          ? BoxDecoration(
                              color: const Color(0xFFBCEBD8),
                              borderRadius: BorderRadius.circular(13),
                            )
                          : null,
                      alignment: Alignment.center,
                      child: Icon(
                        tab.icon,
                        size: 14,
                        color: tab == selectedTab
                            ? _green
                            : const Color(0xFF1E3440),
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      tab.label,
                      style: TextStyle(
                        color: tab == selectedTab ? _green : _ink,
                        fontSize: 7,
                        fontWeight: tab == selectedTab
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
