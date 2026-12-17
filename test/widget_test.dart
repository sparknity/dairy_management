import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';
import 'package:dairy_management/features/auth/presentation/staff_sign_in_screen.dart';
import 'package:dairy_management/features/dairy_setup/presentation/dairy_setup_screen.dart';
import 'package:dairy_management/features/dairy_setup/presentation/opening_stock_dues_screen.dart';
import 'package:dairy_management/features/closing/presentation/daily_closing_screen.dart';
import 'package:dairy_management/features/home/presentation/dairy_home_dashboard_screen.dart';
import 'package:dairy_management/features/reports/presentation/reports_analytics_screen.dart';
import 'package:dairy_management/features/onboarding/presentation/welcome_language_screen.dart';
import 'package:dairy_management/features/collection/presentation/farmers_collect_screen.dart';
import 'package:dairy_management/features/khata/presentation/khata_hub_screen.dart';
import 'package:dairy_management/features/khata/presentation/customer_khata_screen.dart';
import 'package:dairy_management/features/khata/presentation/farmer_khata_screen.dart';
import 'package:dairy_management/features/khata/presentation/farmer_payment_screen.dart';
import 'package:dairy_management/features/more/presentation/more_menu_screen.dart';
import 'package:dairy_management/features/more/presentation/approvals_unlock_screen.dart';
import 'package:dairy_management/features/navigation/presentation/dairy_bottom_navigation.dart';
import 'package:dairy_management/features/production/domain/production_batch.dart';
import 'package:dairy_management/features/production/presentation/production_batch_history_screen.dart';
import 'package:dairy_management/features/rates/presentation/milk_rates_screen.dart';
import 'package:dairy_management/main.dart';

void main() {
  testWidgets('Staff & Permissions is reachable and manages demo staff', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(345, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: MoreMenuScreen(onNavigate: (_) {})),
    );
    await tester.ensureVisible(find.byKey(const ValueKey('moreMenustaff')));
    await tester.tap(find.byKey(const ValueKey('moreMenustaff')));
    await tester.pumpAndSettle();
    expect(find.text('29 · Staff & Permissions'), findsOneWidget);
    expect(find.text('Rajesh Deshmukh'), findsOneWidget);
    expect(find.text('Anand Patil'), findsOneWidget);
    expect(find.text('Vikram Kadam'), findsOneWidget);
    expect(find.text('Khata Hidden'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('staffActivevikram_staff')));
    await tester.pumpAndSettle();
    expect(find.text('vikram_staff • Disabled'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('editModulesvikram_staff')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('modulevikram_staffProduce')));
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('Produce ON'), findsNWidgets(2));

    await tester.tap(find.byKey(const ValueKey('addStaff')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('newStaffName')),
      'Maya Joshi',
    );
    await tester.enterText(
      find.byKey(const ValueKey('newStaffUsername')),
      'maya_staff',
    );
    await tester.tap(find.byKey(const ValueKey('confirmAddStaff')));
    await tester.pumpAndSettle();
    expect(find.text('Maya Joshi'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('staffPermissionsBack')));
    await tester.pumpAndSettle();
    expect(find.text('26 · More Menu'), findsOneWidget);
  });

  testWidgets('More Menu opens offline sync and backup actions', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(345, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: MoreMenuScreen(onNavigate: (_) {})),
    );
    await tester.ensureVisible(find.byKey(const ValueKey('moreMenusync')));
    await tester.tap(find.byKey(const ValueKey('moreMenusync')));
    await tester.pumpAndSettle();

    expect(find.text('30 · Offline Sync & Data Backup'), findsOneWidget);
    expect(find.text('3 Entries Waiting to Sync'), findsOneWidget);
    expect(find.text('Needs Attention (1 Conflict)'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('syncNow')));
    await tester.pumpAndSettle();
    expect(find.text('1 Entry Waiting to Sync'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('resolveSyncConflict')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('keepLocalSyncRecord')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('syncConflictCard')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('syncNow')));
    await tester.pumpAndSettle();
    expect(find.text('0 Entries Waiting to Sync'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('exportFullData')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('exportCsv')));
    await tester.pumpAndSettle();
    expect(find.text('CSV export preview prepared locally.'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('restoreFromBackup')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('backupFileName')),
      'dairy_backup.csv',
    );
    await tester.tap(find.byKey(const ValueKey('previewBackupRestore')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Restore preview for dairy_backup.csv opened. No data was changed.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('offlineSyncBack')));
    await tester.pumpAndSettle();
    expect(find.text('26 · More Menu'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('More Menu opens searchable Owner Audit Log', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(345, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: MoreMenuScreen(onNavigate: (_) {})),
    );
    await tester.ensureVisible(find.byKey(const ValueKey('moreMenuauditLog')));
    await tester.tap(find.byKey(const ValueKey('moreMenuauditLog')));
    await tester.pumpAndSettle();

    expect(find.text('31 · Owner Audit Log'), findsOneWidget);
    expect(find.text('Owner Only'), findsOneWidget);
    expect(
      find.text('Paneer -1.5 kg approved by Rajesh (Owner)'),
      findsOneWidget,
    );
    expect(find.text('Kisan Kale 8.0 L Cow marked Reversed'), findsOneWidget);
    expect(find.text('Buffalo Milk: ₹ 56.00 → ₹ 58.40 / L'), findsOneWidget);
    expect(
      find.text('Immutable trail — posted entries are never deleted'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('auditFilterReversals')));
    await tester.pumpAndSettle();
    expect(find.text('Kisan Kale 8.0 L Cow marked Reversed'), findsOneWidget);
    expect(find.text('Rate Updated'), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('auditSearchField')),
      'Kisan',
    );
    await tester.pumpAndSettle();
    expect(find.text('Kisan Kale 8.0 L Cow marked Reversed'), findsOneWidget);
    expect(find.text('Reason: Wrong shift entered'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('ownerAuditBack')));
    await tester.pumpAndSettle();
    expect(find.text('26 · More Menu'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Milk rates supports editing, chart toggle, save, and back', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(345, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Map<String, double>? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await Navigator.of(context).push<Map<String, double>>(
                  MaterialPageRoute<Map<String, double>>(
                    builder: (_) => const MilkRatesScreen(),
                  ),
                );
              },
              child: const Text('Open rates'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open rates'));
    await tester.pumpAndSettle();

    expect(find.text('28 · Milk Rates & FAT/SNF Chart'), findsOneWidget);
    expect(find.text('Raw Milk Purchase Rates'), findsOneWidget);
    expect(find.text('Finished Product Rates'), findsOneWidget);
    expect(find.text('₹  58.40 / L'), findsOneWidget);
    expect(find.text('₹ 59.5'), findsNothing);
    expect(find.text('Edit Rate Grid'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(
      find.byKey(const ValueKey('milkRateRowCow Milk')),
    );
    await tester.tap(find.byKey(const ValueKey('milkRateRowCow Milk')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('editRateInputCow Milk')),
      '40.25',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('₹  40.25 / L'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('fatSnfRateChartToggle')));
    await tester.pumpAndSettle();
    expect(find.text('FAT 6.5 / SNF 9.0'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('fatSnfRateChartToggle')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('fatSnfRateRow0')));
    await tester.tap(find.byKey(const ValueKey('fatSnfRateRow0')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('editFatSnfRate0')),
      '60.75',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('₹ 60.75'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('saveEffectiveRates')),
    );
    await tester.tap(find.byKey(const ValueKey('saveEffectiveRates')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ratesSavedStatus')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('milkRatesBack')));
    await tester.pumpAndSettle();
    expect(result?['Cow Milk'], 40.25);
    expect(tester.takeException(), isNull);
  });

  testWidgets('More Menu opens the Milk Rates screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(345, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: MoreMenuScreen(onNavigate: (_) {})),
    );
    await tester.ensureVisible(find.byKey(const ValueKey('moreMenurates')));
    await tester.tap(find.byKey(const ValueKey('moreMenurates')));
    await tester.pumpAndSettle();
    expect(find.text('28 · Milk Rates & FAT/SNF Chart'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('milkRatesBack')));
    await tester.pumpAndSettle();
    expect(find.text('26 · More Menu'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the DairyLedger splash screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const DairyLedgerApp());

    expect(find.text('DairyLedger'), findsOneWidget);
    expect(find.text('Simple Dairy Operations & Khata'), findsOneWidget);
    expect(find.text('Version 1.0  •  Offline Ready'), findsOneWidget);
    expect(
      find.text('You have pushed the button this many times:'),
      findsNothing,
    );
  });

  testWidgets('staff sign-in screen validates empty credentials', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(262, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: StaffSignInScreen()));

    expect(find.text('03 · Staff Sign-In'), findsOneWidget);
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Quick Unlock with PIN'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your username'), findsNWidgets(2));
    expect(find.text('Enter your password'), findsNWidgets(2));

    await tester.tap(find.text('Quick Unlock with PIN'));
    await tester.pumpAndSettle();
    expect(find.text('Staff PIN'), findsOneWidget);

    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your 4 to 6 digit PIN'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('welcome page opens the staff sign-in screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: WelcomeLanguageScreen()));
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('03 · Staff Sign-In'), findsOneWidget);
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dairy setup navigates to opening stock and balances', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(300, 840);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: DairySetupScreen()));

    expect(find.text('04 · Dairy Setup & Base Rates'), findsOneWidget);
    expect(find.text('Shree Ganesh Dairy'), findsOneWidget);
    expect(find.text('Cow Milk Buy'), findsOneWidget);
    expect(find.text('Save & Open Home'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Add Opening Stock & Khata Dues (Go-Live)'));
    await tester.pumpAndSettle();
    expect(find.text('05 · Opening Stock & Dues (Go-Live)'), findsOneWidget);
    expect(find.text('Opening Stock Today'), findsOneWidget);
    expect(find.text('Owner Go-Live Sign-Off'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opening dues can be edited and baseline validates', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(316, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: OpeningStockDuesScreen()));

    expect(find.text('Opening Stock & Dues'), findsOneWidget);
    expect(find.text('₹ 12,400'), findsOneWidget);
    expect(find.text('₹ 5,800'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Edit / CSV').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, '15000');
    await tester.tap(find.text('Save').last);
    await tester.pumpAndSettle();
    expect(find.text('₹ 15,000'), findsOneWidget);

    await tester.tap(find.text('Save Baseline & Open Home'));
    await tester.pumpAndSettle();
    expect(find.text('06 · Home Dashboard'), findsOneWidget);
    expect(find.text('Good Morning, Rajesh'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard renders core summary and action areas', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(345, 1040);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: DairyHomeDashboardScreen(dairyName: 'Shree Ganesh Dairy'),
      ),
    );

    expect(find.text('Shree Ganesh Dairy'), findsOneWidget);
    expect(find.text('Milk Received'), findsOneWidget);
    expect(find.text('Today’s Milk Balance'), findsOneWidget);
    expect(find.text('Pending Payouts'), findsOneWidget);
    expect(find.text('Close Day'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard More opens menu and returns through Back', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(345, 1040);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: DairyHomeDashboardScreen(dairyName: 'Shree Ganesh Dairy'),
      ),
    );
    await tester.tap(find.text('More').last);
    await tester.pumpAndSettle();
    expect(find.text('26 · More Menu'), findsOneWidget);
    expect(find.text('OWNER CONTROLS'), findsOneWidget);
    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    expect(find.text('06 · Home Dashboard'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('More Menu renders sections and routes to operations', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(337, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    DairyNavigationTab? selectedTab;
    await tester.pumpWidget(
      MaterialApp(home: MoreMenuScreen(onNavigate: (tab) => selectedTab = tab)),
    );
    expect(find.text('26 · More Menu'), findsOneWidget);
    expect(find.text('OPERATIONS'), findsOneWidget);
    expect(find.text('OWNER CONTROLS'), findsOneWidget);
    expect(find.text('REPORTS'), findsOneWidget);
    expect(find.text('ACCOUNT & SYNC'), findsOneWidget);
    expect(find.text('Stock Inventory'), findsOneWidget);
    expect(find.text('Customers & Opening Dues'), findsOneWidget);
    expect(find.text('2 Pending'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.byKey(const ValueKey('moreMenuapprovals')));
    await tester.tap(find.byKey(const ValueKey('moreMenuapprovals')));
    await tester.pumpAndSettle();
    expect(find.text('27 · Approvals & Day Unlock'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('approveApprovalCollection Reversal')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Approve').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('approvalsBack')));
    await tester.pumpAndSettle();
    expect(find.text('1 Pending'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('moreMenucustomers')));
    await tester.tap(find.byKey(const ValueKey('moreMenucustomers')));
    await tester.pumpAndSettle();
    expect(find.text('Total Customer Receivable'), findsOneWidget);
    expect(find.text('19 · Khata Hub — Customers (Due)'), findsOneWidget);
    await tester.tap(find.text('More').last);
    await tester.pumpAndSettle();
    expect(find.text('26 · More Menu'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('moreMenureports')));
    await tester.pumpAndSettle();
    expect(find.text('25 · Reports & Analytics'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('reportsBack')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    expect(selectedTab, DairyNavigationTab.home);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Approvals can be reviewed and closed day unlock is audited', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(337, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: ApprovalsUnlockScreen()));
    expect(find.text('27 · Approvals & Day Unlock'), findsOneWidget);
    expect(find.text('PENDING APPROVALS (2)'), findsOneWidget);
    expect(
      find.text('Ramesh Kulkarni • 12.5 L Buffalo (₹ 730)'),
      findsOneWidget,
    );
    expect(find.text('Paneer -1.5 kg • Cooling tray spoilage'), findsOneWidget);
    expect(find.text('10 Dec 2026'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(
      find.byKey(const ValueKey('approveApprovalCollection Reversal')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Approve').last);
    await tester.pumpAndSettle();
    expect(find.text('Approved'), findsOneWidget);
    expect(find.text('PENDING APPROVALS (1)'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('rejectApprovalStock Wastage')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reject').last);
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a reason for rejecting this request.'),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey('rejectionReasonStock Wastage')),
      'Incorrect stock count',
    );
    await tester.tap(find.text('Reject').last);
    await tester.pumpAndSettle();
    expect(find.text('Rejected'), findsOneWidget);
    expect(find.text('PENDING APPROVALS (0)'), findsOneWidget);
    expect(find.text('Owner note: Incorrect stock count'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('unlockClosedDay')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirmDayUnlock')));
    await tester.pumpAndSettle();
    expect(find.text('An audit reason is required.'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('dayUnlockAuditReason')),
      'Correct a late milk collection entry',
    );
    await tester.tap(find.byKey(const ValueKey('confirmDayUnlock')));
    await tester.pumpAndSettle();
    expect(find.text('Unlocked'), findsNWidgets(2));
    expect(find.byKey(const ValueKey('dayUnlockAuditEntry')), findsOneWidget);
    expect(
      find.textContaining('Correct a late milk collection entry'),
      findsNWidgets(2),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Reports & Analytics renders summaries and export options', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(337, 819);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: ReportsAnalyticsScreen()));

    expect(find.text('25 · Reports & Analytics'), findsOneWidget);
    expect(find.text('01–10 Dec 2026 (10-Day Cycle)'), findsOneWidget);
    expect(find.text('6,240 L'), findsOneWidget);
    expect(find.text('680 kg'), findsOneWidget);
    expect(find.text('₹ 1,92,000'), findsOneWidget);
    expect(find.text('Milk & Production Trend'), findsOneWidget);
    expect(find.text('₹ 1,12,000'), findsOneWidget);
    expect(find.text('Download / Share Reports'), findsOneWidget);
    expect(find.text('Export PDF / Excel'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('reportChipFarmer Khata')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('changeReportDate')));
    await tester.pumpAndSettle();
    expect(find.text('Select report cycle'), findsOneWidget);
    Navigator.of(tester.element(find.text('Select report cycle'))).pop();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('exportReport')));
    await tester.tap(find.byKey(const ValueKey('exportReport')));
    await tester.pumpAndSettle();
    expect(find.text('Export Report'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard Close Day opens and approves Daily Closing', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(345, 1040);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: DairyHomeDashboardScreen(dairyName: 'Shree Ganesh Dairy'),
      ),
    );
    await tester.tap(find.text('Close Day'));
    await tester.pumpAndSettle();
    expect(
      find.text('24 · Daily Closing — Physical Milk Check'),
      findsOneWidget,
    );
    expect(find.text('Physical Milk Check'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('approveDailyClosing')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Approve & Lock'));
    await tester.pumpAndSettle();
    expect(find.text('06 · Home Dashboard'), findsOneWidget);
    expect(find.text('Day Closed'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Daily Closing logs milk variance before locking', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(220, 522);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: DailyClosingScreen()));
    expect(find.text('11 Dec 2026'), findsOneWidget);
    expect(find.text('642.5 L'), findsOneWidget);
    expect(find.text('Book Closing: 35.0 L'), findsOneWidget);
    expect(find.text('−0.8 L Diff'), findsOneWidget);
    expect(find.text('Matched'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('fileWastageAdjustment')));
    await tester.pumpAndSettle();
    expect(find.text('File Wastage Adjustment'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Save Adjustment'));
    await tester.pumpAndSettle();
    expect(
      find.text('0.8 L Cow Milk difference logged as wastage.'),
      findsOneWidget,
    );
    expect(find.text('Wastage 3.3 L'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Khata filters accounts, records payments, and navigates', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(330, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    DairyNavigationTab? selectedTab;
    await tester.pumpWidget(
      MaterialApp(home: KhataHubScreen(onNavigate: (tab) => selectedTab = tab)),
    );

    expect(find.text('Total Farmer Payable'), findsOneWidget);
    expect(find.text('₹ 42,800'), findsOneWidget);
    expect(find.text('Ramesh Kulkarni'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Customers (Due)'));
    await tester.pumpAndSettle();
    expect(find.text('19 · Khata Hub — Customers (Due)'), findsOneWidget);
    expect(find.text('Total Customer Receivable'), findsOneWidget);
    expect(find.text('₹ 14,320'), findsOneWidget);
    expect(find.text('6 Accounts'), findsOneWidget);
    expect(find.text('Mahalaxmi Sweets'), findsOneWidget);
    expect(find.text('Sai Dairy Mart'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('khataFilterOverdue')));
    await tester.pumpAndSettle();
    expect(find.text('Hotel Annapurna'), findsOneWidget);
    expect(find.text('Sai Dairy Mart'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('khataFilterPartial')));
    await tester.pumpAndSettle();
    expect(find.text('Shri Foods'), findsOneWidget);
    expect(find.text('Hotel Annapurna'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('khataFilterAll')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('viewKhataHotel Annapurna')));
    await tester.pumpAndSettle();
    expect(find.text('22 · Customer Khata — Hotel Annapurna'), findsOneWidget);
    expect(find.text('Wholesale • #C-004'), findsOneWidget);
    expect(find.text('₹ 3,200'), findsOneWidget);
    expect(find.textContaining('Opening ₹ 1,200'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('customerKhataBack')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Farmers (Pay)'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('viewKhataRamesh Kulkarni')));
    await tester.pumpAndSettle();
    expect(find.text('21 · Farmer Khata — Ramesh Kulkarni'), findsOneWidget);
    expect(find.text('Village Khed • #F-104'), findsOneWidget);
    expect(find.text('Net Pending Balance'), findsOneWidget);
    expect(find.text('₹ 8,420'), findsOneWidget);
    expect(find.textContaining('Morning Milk (12.5 L)'), findsOneWidget);
    expect(find.textContaining('Opening Balance'), findsOneWidget);
    expect(find.text('4 entries'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('farmerKhataPayMoney')));
    await tester.pumpAndSettle();
    expect(find.text('23 · Record Payment'), findsOneWidget);
    expect(find.byKey(const ValueKey('farmerPaymentModeUPI')), findsOneWidget);
    expect(find.byKey(const ValueKey('farmerPaymentModeCash')), findsOneWidget);
    expect(find.text('upi@shreeganeshdairy'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('farmerPaymentAmount')))
          .controller!
          .text,
      '5,000',
    );
    await tester.enterText(
      find.byKey(const ValueKey('farmerPaymentAmount')),
      '1000',
    );
    await tester.tap(find.byKey(const ValueKey('confirmFarmerPayment')));
    await tester.pumpAndSettle();
    expect(find.text('₹ 7,420'), findsOneWidget);
    expect(find.text('5 entries'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('farmerKhataBack')));
    await tester.pumpAndSettle();
    expect(find.text('₹ 41,800'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('payKhataRamesh Kulkarni')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('khataPaymentAmount')),
      '2000',
    );
    await tester.tap(find.text('Record Payment'));
    await tester.pumpAndSettle();
    expect(find.text('₹ 39,800'), findsOneWidget);
    expect(find.text('₹ 5,420'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('viewKhataRamesh Kulkarni')));
    await tester.pumpAndSettle();
    expect(find.text('₹ 5,420'), findsOneWidget);
    expect(find.text('6 entries'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('farmerKhataBack')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Produce').last);
    await tester.pumpAndSettle();
    expect(selectedTab, DairyNavigationTab.produce);
    expect(tester.takeException(), isNull);
  });

  testWidgets('customer Khata opens add and edit forms and saves changes', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(240, 535);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: KhataHubScreen(onNavigate: (_) {})),
    );
    await tester.tap(find.text('Customers (Due)'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('addKhataEntry')));
    await tester.pumpAndSettle();

    expect(find.text('20 · Add / Edit Customer'), findsOneWidget);
    expect(find.text('Add Customer'), findsOneWidget);
    expect(find.text('Opening Khata at Go-Live'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.enterText(
      find.byKey(const ValueKey('customerNameInput')),
      'New Buyer',
    );
    await tester.enterText(
      find.byKey(const ValueKey('customerMobileInput')),
      '9876543210',
    );
    await tester.enterText(
      find.byKey(const ValueKey('customerOpeningBalanceInput')),
      '950',
    );
    await tester.tap(find.byKey(const ValueKey('saveCustomer')));
    await tester.pumpAndSettle();
    expect(find.text('New Buyer'), findsOneWidget);
    expect(find.text('₹ 15,270'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('viewKhataNew Buyer')));
    await tester.pumpAndSettle();
    expect(find.text('22 · Customer Khata — New Buyer'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('customerKhataEditCustomer')));
    await tester.pumpAndSettle();
    expect(find.text('Edit Customer'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('customerNameInput')),
      'New Buyer Limited',
    );
    await tester.enterText(
      find.byKey(const ValueKey('customerOpeningBalanceInput')),
      '1200',
    );
    await tester.tap(find.byKey(const ValueKey('saveCustomer')));
    await tester.pumpAndSettle();
    expect(find.text('New Buyer Limited'), findsOneWidget);
    expect(find.text('₹ 1,200'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('customerKhataBack')));
    await tester.pumpAndSettle();
    expect(find.text('New Buyer Limited'), findsOneWidget);
    expect(find.text('₹ 15,520'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Farmer Khata detail fits compact screen and records feed', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(220, 522);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final account = FarmerKhataAccount(
      name: 'Ramesh Kulkarni',
      village: 'Village Khed',
      code: 'F-104',
      openingBalance: 1200,
      milkTotal: 13420,
      paidAndFeed: 6200,
      balance: 8420,
      recentEntries: [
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
      ],
    );
    await tester.pumpWidget(
      MaterialApp(home: FarmerKhataScreen(account: account)),
    );

    expect(find.text('21 · Farmer Khata — Ramesh Kulkarni'), findsOneWidget);
    expect(find.text('₹ 8,420'), findsOneWidget);
    expect(find.text('4 entries'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('farmerKhataAdvanceFeed')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('farmerAdjustmentTypeCattle Feed')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('farmerAdjustmentAmount')),
      '1200',
    );
    await tester.tap(find.text('Add Entry'));
    await tester.pumpAndSettle();
    expect(find.text('₹ 7,220'), findsOneWidget);
    expect(find.text('5 entries'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Customer Khata receives payments and shows reminder', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(220, 522);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final account = CustomerKhataAccount(
      name: 'Hotel Annapurna',
      businessType: 'Wholesale',
      code: 'C-004',
      mobile: '+91 98230 11420',
      openingBalance: 1200,
      supplyTotal: 5000,
      receivedTotal: 3000,
      outstandingBalance: 3200,
      isActive: true,
      recentEntries: [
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
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: CustomerKhataScreen(
          account: account,
          onEditCustomer: () async {},
        ),
      ),
    );

    expect(find.text('22 · Customer Khata — Hotel Annapurna'), findsOneWidget);
    expect(find.text('Wholesale • #C-004'), findsOneWidget);
    expect(find.text('₹ 3,200'), findsOneWidget);
    expect(find.text('4 entries'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('customerKhataReceiveMoney')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('customerKhataPaymentAmount')),
      '1000',
    );
    await tester.tap(find.text('Receive').last);
    await tester.pumpAndSettle();
    expect(find.text('₹ 2,200'), findsOneWidget);
    expect(find.text('5 entries'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('customerKhataReminder')));
    await tester.pumpAndSettle();
    expect(find.text('WhatsApp Reminder'), findsNWidgets(2));
    expect(find.textContaining('Hotel Annapurna'), findsWidgets);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Record Payment fits the compact screen and updates Khata', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(225, 520);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final account = FarmerKhataAccount(
      name: 'Ramesh Kulkarni',
      village: 'Village Khed',
      code: 'F-104',
      openingBalance: 1200,
      milkTotal: 13420,
      paidAndFeed: 6200,
      balance: 8420,
      recentEntries: [],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push<bool>(
                  MaterialPageRoute<bool>(
                    builder: (_) => FarmerPaymentScreen(account: account),
                  ),
                ),
                child: const Text('Open Payment'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open Payment'));
    await tester.pumpAndSettle();

    expect(find.text('23 · Record Payment'), findsOneWidget);
    expect(find.text('Choose Mode'), findsOneWidget);
    expect(find.text('upi@shreeganeshdairy'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('farmerPaymentPresetHalf')));
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('farmerPaymentAmount')))
          .controller!
          .text,
      '4,210',
    );
    await tester.tap(find.byKey(const ValueKey('farmerPaymentModeCash')));
    await tester.enterText(
      find.byKey(const ValueKey('farmerPaymentNote')),
      'Cash till',
    );
    await tester.tap(find.byKey(const ValueKey('confirmFarmerPayment')));
    await tester.pumpAndSettle();

    expect(account.balance, 4210);
    expect(account.paidAndFeed, 10410);
    expect(
      account.recentEntries.single.description,
      'Cash Payment • Cash till',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Produce opens production and saves production and sale entries',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(347, 768);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: DairyHomeDashboardScreen(dairyName: 'Shree Ganesh Dairy'),
        ),
      );
      await tester.tap(find.text('Produce').first);
      await tester.pumpAndSettle();

      expect(find.text('13 · Produce — Make Product'), findsOneWidget);
      expect(find.text('Production'), findsOneWidget);
      expect(find.text('Paneer'), findsWidgets);
      expect(find.text('145 L in stock'), findsOneWidget);
      expect(find.text('Yield: 18% (For review only)'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Save Production'));
      await tester.pumpAndSettle();
      expect(find.text('Production saved for this session.'), findsOneWidget);
      expect(
        find.text('Cow Milk left: 45 L • Paneer stock: 48 kg'),
        findsOneWidget,
      );

      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(find.text('15 · Production Batch History'), findsOneWidget);
      expect(find.text('Production Batches'), findsOneWidget);
      expect(
        find.text('100 L Cow Milk → 18.0 kg Paneer • 2.0 L loss'),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Back to production'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Direct Milk Sale'));
      await tester.pumpAndSettle();
      expect(find.text('14 · Produce — Direct Milk Sale'), findsOneWidget);
      expect(find.text('Direct Tank Milk Sale'), findsOneWidget);
      expect(find.text('310 L in tank'), findsOneWidget);
      expect(find.text('260 L in tank'), findsOneWidget);
      expect(find.text('Remaining Cow Milk Tank: 125 L'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('directSalePreset100')));
      await tester.pump();
      expect(find.text('Remaining Cow Milk Tank: 210 L'), findsOneWidget);
      await tester.tap(find.text('Record Direct Milk Sale'));
      await tester.pumpAndSettle();
      expect(
        find.text('Direct milk sale recorded for this session.'),
        findsOneWidget,
      );
      expect(find.text('Remaining Cow Milk Tank: 210 L'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('directSaleTankBuffalo Milk')),
      );
      await tester.pump();
      expect(find.text('Remaining Buffalo Milk Tank: 260 L'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('directSaleQuantityInput')),
        '300',
      );
      await tester.pump();
      await tester.tap(find.text('Record Direct Milk Sale'));
      await tester.pumpAndSettle();
      expect(
        find.text('Enter a quantity between 0 and 260 L.'),
        findsOneWidget,
      );
      expect(find.text('Remaining Buffalo Milk Tank: 0 L'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('directSaleQuantityInput')),
        '50',
      );
      await tester.enterText(
        find.byKey(const ValueKey('directSaleNoteInput')),
        'Morning counter',
      );
      await tester.tap(find.text('Record Direct Milk Sale'));
      await tester.pumpAndSettle();
      expect(find.text('Remaining Buffalo Milk Tank: 210 L'), findsOneWidget);

      await tester.tap(find.text('Collect').last);
      await tester.pumpAndSettle();
      expect(find.text('07 · Collect — Farmers List'), findsOneWidget);
      await tester.tap(find.text('Home').last);
      await tester.pumpAndSettle();
      expect(find.text('06 · Home Dashboard'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('dashboard Stock shortcut opens editable stock inventory', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(370, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: DairyHomeDashboardScreen(dairyName: 'Shree Ganesh Dairy'),
      ),
    );
    await tester.tap(find.text('Stock').last);
    await tester.pumpAndSettle();

    expect(find.text('16 · Stock Inventory'), findsOneWidget);
    expect(find.text('Stock Inventory'), findsOneWidget);
    expect(find.text('1 Pending • Paneer −1.5 kg'), findsOneWidget);
    expect(find.text('18.5 kg'), findsOneWidget);
    expect(find.text('45.0 L'), findsOneWidget);
    expect(find.text('180.0 L'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('inventoryFilterMilk')));
    await tester.pumpAndSettle();
    expect(find.text('Cow Milk'), findsOneWidget);
    expect(find.text('Buffalo Milk'), findsOneWidget);
    expect(find.text('Paneer'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('inventoryFilterAll')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('pendingStockReview')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark Reviewed'));
    await tester.pumpAndSettle();
    expect(find.text('1 Pending • Paneer −1.5 kg'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('inventoryItemPaneer')));
    await tester.pumpAndSettle();
    expect(find.text('17 · Item Ledger & Wastage'), findsOneWidget);
    expect(find.text('Paneer Ledger'), findsOneWidget);
    expect(find.text('18.5 kg'), findsOneWidget);
    expect(find.text('Production #B-04'), findsOneWidget);
    expect(find.text('Wastage (-)'), findsOneWidget);
    expect(find.text('Requires Owner approval'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Adjust (+/-)'));
    await tester.pumpAndSettle();
    expect(find.text('Add Stock'), findsOneWidget);
    expect(find.text('Remove Stock'), findsOneWidget);
    await tester.tap(find.text('Wastage (-)'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('ledgerQuantityInput')),
      '2.0',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit Adjustment'));
    await tester.pumpAndSettle();
    expect(
      find.text('Submitted for owner approval; current stock is unchanged.'),
      findsOneWidget,
    );
    expect(find.text('Spoilage (Pending)'), findsOneWidget);
    expect(find.text('18.5 kg'), findsOneWidget);

    await tester.tap(find.byTooltip('Back to stock inventory'));
    await tester.pumpAndSettle();
    expect(find.text('16 · Stock Inventory'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('adjustStockButton')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('adjustmentQuantityInput')),
      '3',
    );
    await tester.tap(find.text('Save Adjustment'));
    await tester.pumpAndSettle();
    expect(find.text('21.5 kg'), findsOneWidget);
    expect(find.text('Low Stock'), findsNothing);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('06 · Home Dashboard'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('production batch history shows and filters the daily batches', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: ProductionBatchHistoryScreen(batches: sampleProductionBatches),
      ),
    );

    expect(find.text('15 · Production Batch History'), findsOneWidget);
    expect(find.text('Production Batches'), findsOneWidget);
    expect(find.text('14 May'), findsOneWidget);
    expect(
      find.text('4 Entries  •  335 L Used  •  74.2 kg Made'),
      findsOneWidget,
    );
    expect(find.text('Paneer'), findsWidgets);
    expect(find.text('Ghee'), findsWidgets);
    expect(find.text('Direct Milk Sale'), findsOneWidget);
    expect(find.text('Dahi'), findsWidgets);
    expect(tester.takeException(), isNull);

    final directSaleFilter = find.byKey(
      const ValueKey('batchFilterDirect Sale'),
    );
    await tester.ensureVisible(directSaleFilter);
    await tester.pumpAndSettle();
    await tester.tap(directSaleFilter);
    await tester.pumpAndSettle();
    expect(find.text('1 Entry  •  185 L Used  •  0 kg Made'), findsOneWidget);
    expect(find.text('Direct Milk Sale'), findsOneWidget);
    expect(find.text('Paneer'), findsOneWidget);
    expect(find.textContaining('100 L Cow Milk'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard Collect tab opens searchable farmer collection', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(300, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: DairyHomeDashboardScreen(dairyName: 'Shree Ganesh Dairy'),
      ),
    );
    await tester.tap(find.text('Collect').last);
    await tester.pumpAndSettle();

    expect(find.text('07 · Collect — Farmers List'), findsOneWidget);
    expect(find.text('Farmers & Collect'), findsOneWidget);
    expect(find.text('Ramesh Kulkarni'), findsOneWidget);
    expect(find.text('Sunita Pawar'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Pending').first);
    await tester.pumpAndSettle();
    expect(find.text('Ramesh Kulkarni'), findsOneWidget);
    expect(find.text('Sunita Pawar'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('All').first);
    await tester.enterText(
      find.byKey(const ValueKey('farmerSearchField')),
      'Vitthal',
    );
    await tester.pumpAndSettle();
    expect(find.text('Vitthal More'), findsOneWidget);
    expect(find.text('Ramesh Kulkarni'), findsNothing);

    await tester.enterText(find.byKey(const ValueKey('farmerSearchField')), '');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Collect').first);
    await tester.pumpAndSettle();
    expect(find.text('10 · Quick Collect Sheet'), findsOneWidget);
    expect(find.text('Rate: ₹ 58.40/L'), findsOneWidget);
    expect(find.text('12.5 L'), findsNWidgets(2));
    await tester.tap(find.text('20 L'));
    await tester.pumpAndSettle();
    expect(find.text('Amount: ₹ 1,168'), findsOneWidget);
    await tester.tap(find.text('Save Collection • ₹ 1,168'));
    await tester.pumpAndSettle();
    expect(find.text('20.0 L recorded for this session.'), findsOneWidget);

    await tester.tap(find.text('Today Log (43)'));
    await tester.pumpAndSettle();
    expect(find.text('08 · Collect — Today Log (Morning)'), findsOneWidget);
    expect(find.text('Morning (25)'), findsOneWidget);
    expect(find.text('394.5 L'), findsOneWidget);
    expect(find.text('Suresh Jadhav'), findsOneWidget);
    expect(find.text('Kisan Kale'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Unsynced').first);
    await tester.pumpAndSettle();
    expect(find.text('Suresh Jadhav'), findsNothing);
    expect(find.text('Kisan Kale'), findsNothing);
    expect(find.text('Ramesh Kulkarni'), findsNWidgets(2));

    await tester.tap(find.text('Evening (18)'));
    await tester.pumpAndSettle();
    expect(find.text('09 · Collect — Today Log (Evening)'), findsOneWidget);
    expect(find.text('248.0 L'), findsOneWidget);
    expect(find.text('1.5 L'), findsOneWidget);
    expect(find.text('₹ 12,480'), findsOneWidget);
    expect(find.text('Sunita Pawar'), findsOneWidget);
    expect(find.text('Vitthal More'), findsOneWidget);
    expect(find.text('Prakash Shinde'), findsOneWidget);

    await tester.tap(find.text('Morning (25)').last);
    await tester.pumpAndSettle();
    expect(find.text('08 · Collect — Today Log (Morning)'), findsOneWidget);

    await tester.tap(find.text('Produce').last);
    await tester.pumpAndSettle();
    expect(find.text('13 · Produce — Make Product'), findsOneWidget);
    await tester.tap(find.text('Collect').last);
    await tester.pumpAndSettle();
    expect(find.text('07 · Collect — Farmers List'), findsOneWidget);
    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    expect(find.text('06 · Home Dashboard'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('quality review updates rate and saves rejected milk correctly', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(330, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: FarmersCollectScreen(dairyName: 'Shree Ganesh Dairy'),
      ),
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Collect').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Fat / SNF / Reject'));
    await tester.pumpAndSettle();

    expect(find.text('11 · Quality (FAT/SNF) & Reject'), findsOneWidget);
    expect(find.text('Ramesh Kulkarni • Morning'), findsOneWidget);
    expect(find.textContaining('₹ 61.20 / L'), findsOneWidget);
    expect(find.text('Sour'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.enterText(
      find.byKey(const ValueKey('fat %QualityInput')),
      '7.0',
    );
    await tester.pump();
    expect(find.textContaining('₹ 61.40 / L'), findsOneWidget);

    await tester.tap(find.text('Save Quality & Collection'));
    await tester.pumpAndSettle();
    expect(find.text('12.5 L recorded for this session.'), findsOneWidget);

    await tester.tap(find.text('Today Log (43)'));
    await tester.pumpAndSettle();
    expect(find.text('₹ 645'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('farmers can be added and edited from the farmer list', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(330, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: FarmersCollectScreen(dairyName: 'Shree Ganesh Dairy'),
      ),
    );
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();

    expect(find.text('12 · Add / Edit Farmer'), findsOneWidget);
    expect(find.text('Add Farmer'), findsOneWidget);
    expect(find.text('#F-115'), findsOneWidget);
    expect(find.text('Opening Balance'), findsOneWidget);
    expect(find.text('Active Farmer'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.enterText(
      find.byKey(const ValueKey('farmerNameInput')),
      'Anita Patil',
    );
    await tester.enterText(
      find.byKey(const ValueKey('farmerVillageInput')),
      'Village Chakan',
    );
    await tester.tap(find.text('Save Farmer'));
    await tester.pumpAndSettle();
    expect(find.text('Anita Patil'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit farmer').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit Farmer'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('farmerNameInput')),
      'Ramesh Edited',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Save Changes'));
    await tester.pumpAndSettle();
    expect(find.text('Ramesh Edited'), findsOneWidget);
    expect(find.text('Ramesh Kulkarni'), findsNothing);
    expect(find.text('Edit Farmer'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dairy setup Save & Open Home opens the dashboard', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: DairySetupScreen()));
    await tester.tap(find.text('Save & Open Home'));
    await tester.pumpAndSettle();

    expect(find.text('06 · Home Dashboard'), findsOneWidget);
    expect(find.text('Shree Ganesh Dairy'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Get Started opens the dairy setup screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: WelcomeLanguageScreen()));
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('04 · Dairy Setup & Base Rates'), findsOneWidget);
    expect(find.text('Default Base Rates'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
