import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class OfflineSyncScreen extends StatefulWidget {
  const OfflineSyncScreen({super.key});

  @override
  State<OfflineSyncScreen> createState() => _OfflineSyncScreenState();
}

class _OfflineSyncScreenState extends State<OfflineSyncScreen> {
  static const _green = Color(0xFF0F5B43);
  static const _ink = Color(0xFF17212B);
  static const _muted = Color(0xFF59656E);
  static const _border = Color(0xFFDCE1DE);
  static const _red = Color(0xFFB3261E);

  int _waitingCount = 3;
  bool _conflictPending = true;
  bool _isSyncing = false;
  final _backupNameController = TextEditingController();

  @override
  void dispose() {
    _backupNameController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _syncNow() async {
    if (_isSyncing || _waitingCount == 0) {
      if (_waitingCount == 0) _showMessage('Everything is already in sync.');
      return;
    }
    setState(() => _isSyncing = true);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    final syncedCount = _waitingCount - (_conflictPending ? 1 : 0);
    setState(() {
      _waitingCount = _conflictPending ? 1 : 0;
      _isSyncing = false;
    });
    _showMessage(
      _conflictPending
          ? '$syncedCount entries synced. 1 conflict still needs attention.'
          : '$syncedCount entries synced successfully.',
    );
  }

  Future<void> _discardConflict() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard local entry?'),
        content: const Text(
          'Remove Ramesh Kulkarni’s 12.5 L Buffalo entry from the local sync queue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('confirmDiscardSyncConflict'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (!mounted || discard != true) return;
    setState(() {
      _conflictPending = false;
      _waitingCount = math.max(0, _waitingCount - 1);
    });
    _showMessage('Conflicting local entry discarded.');
  }

  Future<void> _resolveConflict() async {
    final resolution = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Resolve Sync Conflict'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ramesh Kulkarni • 12.5 L Buffalo'),
            SizedBox(height: 8),
            Text(
              'The server day is already closed. Choose which entry to keep.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          OutlinedButton(
            key: const ValueKey('keepServerSyncRecord'),
            onPressed: () => Navigator.pop(dialogContext, 'server'),
            child: const Text('Use Server'),
          ),
          FilledButton(
            key: const ValueKey('keepLocalSyncRecord'),
            onPressed: () => Navigator.pop(dialogContext, 'local'),
            child: const Text('Keep Local'),
          ),
        ],
      ),
    );
    if (!mounted || resolution == null) return;
    setState(() {
      _conflictPending = false;
      if (resolution == 'server') {
        _waitingCount = math.max(0, _waitingCount - 1);
      }
    });
    _showMessage(
      resolution == 'server'
          ? 'Server record kept; local conflict removed.'
          : 'Conflict resolved. The local entry is ready to sync.',
    );
  }

  Future<void> _exportData() async {
    final format = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Export Full Data'),
        content: const Text(
          'Choose an export format. This demo prepares a local export preview.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          OutlinedButton(
            key: const ValueKey('exportCsv'),
            onPressed: () => Navigator.pop(dialogContext, 'CSV'),
            child: const Text('CSV'),
          ),
          FilledButton(
            key: const ValueKey('exportExcel'),
            onPressed: () => Navigator.pop(dialogContext, 'Excel'),
            child: const Text('Excel'),
          ),
        ],
      ),
    );
    if (!mounted || format == null) return;
    _showMessage('$format export preview prepared locally.');
  }

  Future<void> _restoreBackup() async {
    _backupNameController.clear();
    String? errorText;
    final backupName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Restore From Backup File'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Enter a backup file name to preview the restore. No app data will be changed.',
              ),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('backupFileName'),
                controller: _backupNameController,
                decoration: InputDecoration(
                  labelText: 'Backup file',
                  hintText: 'dairy_backup.csv',
                  errorText: errorText,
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
              key: const ValueKey('previewBackupRestore'),
              onPressed: () {
                final value = _backupNameController.text.trim();
                if (value.isEmpty) {
                  setDialogState(() => errorText = 'Enter a backup file name.');
                  return;
                }
                Navigator.pop(dialogContext, value);
              },
              child: const Text('Preview Restore'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || backupName == null) return;
    _showMessage(
      'Restore preview for $backupName opened. No data was changed.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      body: SafeArea(
        child: CustomPaint(
          painter: const _SyncDotPainter(),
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
                            '30 · Offline Sync & Data Backup',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
              children: [
                _buildOutboxCard(),
                const SizedBox(height: 17),
                if (_conflictPending) ...[
                  _buildConflictCard(),
                  const SizedBox(height: 17),
                ],
                _buildBackupCard(),
              ],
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
              key: const ValueKey('offlineSyncBack'),
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back, size: 17),
              color: _ink,
              tooltip: 'Back',
              visualDensity: VisualDensity.compact,
            ),
            const Expanded(
              child: Text(
                'Offline Sync & Backup',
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
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFC9F4E2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(Icons.circle, size: 6, color: _green),
                  SizedBox(width: 5),
                  Text(
                    'Online',
                    style: TextStyle(
                      color: _green,
                      fontSize: 9,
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

  Widget _buildOutboxCard() {
    return _SyncCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Local Outbox Queue',
                  style: TextStyle(color: _muted, fontSize: 9),
                ),
              ),
              const Icon(Icons.cloud_upload_outlined, color: _green, size: 17),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            '$_waitingCount ${_waitingCount == 1 ? 'Entry' : 'Entries'} Waiting to Sync',
            key: const ValueKey('outboxWaitingCount'),
            style: const TextStyle(
              color: _ink,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Saved safely offline on this phone',
            style: TextStyle(color: _muted, fontSize: 10),
          ),
          const SizedBox(height: 13),
          SizedBox(
            height: 37,
            child: ElevatedButton.icon(
              key: const ValueKey('syncNow'),
              onPressed: _isSyncing ? null : _syncNow,
              icon: _isSyncing
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.sync, size: 16),
              label: Text(_isSyncing ? 'Syncing…' : 'Sync Now'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _green,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                textStyle: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConflictCard() {
    return Container(
      key: const ValueKey('syncConflictCard'),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEFEC),
        border: Border.all(color: const Color(0xFFFFC7BE)),
        borderRadius: BorderRadius.circular(9),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFFFDCD7),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.warning_amber_rounded, color: _red, size: 12),
                  SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      'Needs Attention (1 Conflict)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _red,
                        fontSize: 7,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Ramesh Kulkarni • 12.5 L Buffalo',
            style: TextStyle(
              color: _ink,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Error: 10 Dec is already closed on server',
            style: TextStyle(color: _red, fontSize: 9),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const ValueKey('discardSyncConflict'),
                  onPressed: _discardConflict,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _ink,
                    side: const BorderSide(color: Color(0xFFB8C0BC)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Discard'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  key: const ValueKey('resolveSyncConflict'),
                  onPressed: _resolveConflict,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _green,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Resolve'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBackupCard() {
    return _SyncCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Cloud & Local Backup',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(Icons.cloud_upload_outlined, color: _green, size: 17),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              color: const Color(0xFFC9F4E2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: _green, size: 13),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Daily Auto Cloud Backup ON • Last 06:00 AM',
                    style: const TextStyle(
                      color: _green,
                      fontSize: 9,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 11),
          SizedBox(
            height: 38,
            child: OutlinedButton.icon(
              key: const ValueKey('exportFullData'),
              onPressed: _exportData,
              icon: const Icon(Icons.download_outlined, size: 16),
              label: const Text('Export Full Data (CSV / Excel)'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _ink,
                side: const BorderSide(color: Color(0xFFB8C0BC)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                textStyle: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const SizedBox(height: 7),
          TextButton(
            key: const ValueKey('restoreFromBackup'),
            onPressed: _restoreBackup,
            style: TextButton.styleFrom(
              foregroundColor: _green,
              textStyle: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Text('Restore From Backup File'),
          ),
        ],
      ),
    );
  }
}

class _SyncCard extends StatelessWidget {
  const _SyncCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFDCE1DE)),
        borderRadius: BorderRadius.circular(9),
      ),
      padding: const EdgeInsets.all(14),
      child: child,
    );
  }
}

class _SyncDotPainter extends CustomPainter {
  const _SyncDotPainter();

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
