import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class ApprovalsUnlockScreen extends StatefulWidget {
  const ApprovalsUnlockScreen({super.key});

  @override
  State<ApprovalsUnlockScreen> createState() => _ApprovalsUnlockScreenState();
}

class _ApprovalsUnlockScreenState extends State<ApprovalsUnlockScreen> {
  static const _green = Color(0xFF0F5B43);
  static const _ink = Color(0xFF17212B);
  static const _muted = Color(0xFF59656E);
  static const _border = Color(0xFFDCE1DE);
  final _rejectionReasonController = TextEditingController();
  final _unlockReasonController = TextEditingController();
  final List<_ApprovalRequest> _requests = [
    _ApprovalRequest(
      type: 'Collection Reversal',
      submittedBy: 'Anand (Manager)',
      summary: 'Ramesh Kulkarni • 12.5 L Buffalo (₹ 730)',
      reason: 'Entered Buffalo instead of Cow milk',
      isReversal: true,
    ),
    _ApprovalRequest(
      type: 'Stock Wastage',
      submittedBy: 'Anand (Manager)',
      summary: 'Paneer -1.5 kg • Cooling tray spoilage',
      reason: 'Cooling tray spoilage',
      isReversal: false,
    ),
  ];

  bool _dayUnlocked = false;
  String? _unlockAuditReason;
  String? _unlockAuditEntry;

  int get _pendingCount =>
      _requests.where((request) => request.status == null).length;

  @override
  void dispose() {
    _rejectionReasonController.dispose();
    _unlockReasonController.dispose();
    super.dispose();
  }

  Future<void> _reviewRequest(_ApprovalRequest request, bool approve) async {
    final action = approve ? 'Approve' : 'Reject';
    _rejectionReasonController.clear();
    String? errorText;
    final result = await showDialog<String?>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('$action ${request.type}?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(request.summary),
              const SizedBox(height: 8),
              Text(request.reason),
              if (!approve) ...[
                const SizedBox(height: 8),
                TextField(
                  key: ValueKey('rejectionReason${request.type}'),
                  controller: _rejectionReasonController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Reason for rejection',
                    errorText: errorText,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final reason = _rejectionReasonController.text.trim();
                if (!approve && reason.isEmpty) {
                  setDialogState(
                    () => errorText =
                        'Enter a reason for rejecting this request.',
                  );
                  return;
                }
                Navigator.pop(dialogContext, approve ? '' : reason);
              },
              child: Text(action),
            ),
          ],
        ),
      ),
    );
    final rejectionReason = _rejectionReasonController.text.trim();
    if (!mounted || result == null) return;

    setState(() {
      request
        ..status = approve ? 'Approved' : 'Rejected'
        ..reviewNote = approve ? null : rejectionReason;
    });
    _showMessage(
      approve
          ? '${request.type} approved for this session.'
          : '${request.type} rejected for this session.',
    );
  }

  Future<void> _unlockDay() async {
    _unlockReasonController.clear();
    String? errorText;
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          scrollable: true,
          title: const Text('Unlock Closed Day'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Unlocking 10 Dec 2026 will be recorded in Owner Audit Log.',
              ),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('dayUnlockAuditReason'),
                controller: _unlockReasonController,
                autofocus: true,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Audit reason (required)',
                  hintText: 'Explain why this day needs to be reopened',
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
              key: const ValueKey('confirmDayUnlock'),
              onPressed: () {
                final value = _unlockReasonController.text.trim();
                if (value.isEmpty) {
                  setDialogState(
                    () => errorText = 'An audit reason is required.',
                  );
                  return;
                }
                Navigator.pop(dialogContext, value);
              },
              child: const Text('Unlock Day'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || reason == null) return;

    setState(() {
      _dayUnlocked = true;
      _unlockAuditReason = reason;
      _unlockAuditEntry =
          '10 Dec 2026 unlocked • Owner: Rajesh Patil • $reason';
    });
    _showMessage('10 Dec 2026 unlocked. Reason recorded in Owner Audit Log.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      body: SafeArea(
        child: CustomPaint(
          painter: _ApprovalsDotPainter(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final panelWidth = math.min(constraints.maxWidth - 32, 440.0);
              final panelHeight = math.min(constraints.maxHeight - 56, 900.0);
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
                            '27 · Approvals & Day Unlock',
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
              padding: const EdgeInsets.fromLTRB(13, 10, 13, 12),
              children: [
                _sectionLabel('PENDING APPROVALS ($_pendingCount)'),
                const SizedBox(height: 7),
                for (final request in _requests) ...[
                  _buildApprovalCard(request),
                  const SizedBox(height: 9),
                ],
                const SizedBox(height: 8),
                _sectionLabel('LOCKED CLOSED DAYS'),
                const SizedBox(height: 7),
                _buildLockedDayCard(),
                const SizedBox(height: 9),
                const Text(
                  'Unlocking requires an audit reason logged to Owner Audit',
                  style: TextStyle(color: _muted, fontSize: 8, height: 1.4),
                ),
                if (_unlockAuditEntry != null) ...[
                  const SizedBox(height: 10),
                  _buildAuditEntry(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 54,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(7, 5, 11, 5),
        child: Row(
          children: [
            IconButton(
              key: const ValueKey('approvalsBack'),
              onPressed: () => Navigator.of(context).maybePop(_pendingCount),
              icon: const Icon(Icons.arrow_back, size: 17),
              color: _ink,
              tooltip: 'Back',
              visualDensity: VisualDensity.compact,
            ),
            const Expanded(
              child: Text(
                'Approvals & Day Unlock',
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
                color: const Color(0xFFBCEBD8),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(Icons.shield, color: _green, size: 11),
                  SizedBox(width: 4),
                  Text(
                    'Owner',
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

  Widget _sectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: _ink,
        fontSize: 7,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.35,
      ),
    );
  }

  Widget _buildApprovalCard(_ApprovalRequest request) {
    final statusColor = request.isReversal
        ? const Color(0xFFDCE9FF)
        : const Color(0xFFFFDDDA);
    final statusTextColor = request.isReversal
        ? const Color(0xFF2457A6)
        : const Color(0xFFB3261E);
    final reviewed = request.status != null;

    return Container(
      key: ValueKey('approvalCard${request.type}'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: reviewed ? const Color(0xFFE6E9E7) : statusColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  request.status ?? request.type,
                  style: TextStyle(
                    color: reviewed ? _muted : statusTextColor,
                    fontSize: 7,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'By ${request.submittedBy}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: const TextStyle(color: _ink, fontSize: 7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            request.summary,
            style: const TextStyle(
              color: _ink,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Reason: ${request.reason}',
            style: const TextStyle(color: _muted, fontSize: 9),
          ),
          if (request.reviewNote != null) ...[
            const SizedBox(height: 4),
            Text(
              'Owner note: ${request.reviewNote}',
              style: const TextStyle(color: _muted, fontSize: 8),
            ),
          ],
          if (!reviewed) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: ValueKey('rejectApproval${request.type}'),
                    onPressed: () => _reviewRequest(request, false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _ink,
                      side: const BorderSide(color: Color(0xFFADB8B3)),
                      minimumSize: const Size(0, 38),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: const Text('Reject', style: TextStyle(fontSize: 9)),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: ElevatedButton(
                    key: ValueKey('approveApproval${request.type}'),
                    onPressed: () => _reviewRequest(request, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _green,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: const Size(0, 38),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: const Text(
                      'Approve',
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
        ],
      ),
    );
  }

  Widget _buildLockedDayCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          Icon(
            _dayUnlocked ? Icons.lock_open_outlined : Icons.lock_outline,
            size: 14,
            color: _green,
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              '10 Dec 2026',
              style: TextStyle(
                color: _ink,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _dayUnlocked
                  ? const Color(0xFFFFF1D6)
                  : const Color(0xFFE6E7E4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              _dayUnlocked ? 'Unlocked' : 'Closed',
              style: TextStyle(
                color: _dayUnlocked ? const Color(0xFF805500) : _muted,
                fontSize: 7,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 9),
          OutlinedButton(
            key: const ValueKey('unlockClosedDay'),
            onPressed: _dayUnlocked ? null : _unlockDay,
            style: OutlinedButton.styleFrom(
              foregroundColor: _ink,
              side: const BorderSide(color: Color(0xFFADB8B3)),
              minimumSize: const Size(0, 34),
              padding: const EdgeInsets.symmetric(horizontal: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: Text(
              _dayUnlocked ? 'Unlocked' : 'Unlock Day',
              style: const TextStyle(fontSize: 8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuditEntry() {
    return Container(
      key: const ValueKey('dayUnlockAuditEntry'),
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F6F2),
        border: Border.all(color: const Color(0xFFC9DED1)),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'OWNER AUDIT LOG',
            style: TextStyle(
              color: _green,
              fontSize: 6,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _unlockAuditEntry!,
            style: const TextStyle(color: _ink, fontSize: 8, height: 1.3),
          ),
          if (_unlockAuditReason != null)
            Text(
              'Reason: $_unlockAuditReason',
              style: const TextStyle(color: _muted, fontSize: 7),
            ),
        ],
      ),
    );
  }
}

class _ApprovalRequest {
  _ApprovalRequest({
    required this.type,
    required this.submittedBy,
    required this.summary,
    required this.reason,
    required this.isReversal,
  });

  final String type;
  final String submittedBy;
  final String summary;
  final String reason;
  final bool isReversal;
  String? status;
  String? reviewNote;
}

class _ApprovalsDotPainter extends CustomPainter {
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
