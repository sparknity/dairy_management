import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class StaffPermissionsScreen extends StatefulWidget {
  const StaffPermissionsScreen({super.key});

  @override
  State<StaffPermissionsScreen> createState() => _StaffPermissionsScreenState();
}

class _StaffPermissionsScreenState extends State<StaffPermissionsScreen> {
  static const _green = Color(0xFF0F5B43);
  static const _ink = Color(0xFF17212B);
  static const _muted = Color(0xFF59656E);
  static const _border = Color(0xFFDCE1DE);
  static const _outline = Color(0xFF6457F5);

  final List<_StaffMember> _staff = [
    _StaffMember(
      name: 'Rajesh Deshmukh',
      username: 'rajesh_owner',
      role: 'Owner',
      isOwner: true,
      modules: const {},
    ),
    _StaffMember(
      name: 'Anand Patil',
      username: 'anand_mgr',
      role: 'Manager',
      modules: {'Collect': true, 'Produce': true, 'Khata': true},
      reversalRequested: true,
    ),
    _StaffMember(
      name: 'Vikram Kadam',
      username: 'vikram_staff',
      role: 'Staff',
      modules: {'Collect': true, 'Produce': false, 'Khata': false},
    ),
  ];

  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _addStaff() async {
    _nameController.clear();
    _usernameController.clear();
    var role = 'Staff';
    String? errorText;
    final member = await showDialog<_StaffMember>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Staff'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const ValueKey('newStaffName'),
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Full name'),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const ValueKey('newStaffUsername'),
                controller: _usernameController,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_]')),
                ],
                decoration: const InputDecoration(labelText: 'Username'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                key: const ValueKey('newStaffRole'),
                initialValue: role,
                decoration: const InputDecoration(labelText: 'Role'),
                items: const [
                  DropdownMenuItem(value: 'Manager', child: Text('Manager')),
                  DropdownMenuItem(value: 'Staff', child: Text('Staff')),
                ],
                onChanged: (value) {
                  if (value != null) setDialogState(() => role = value);
                },
              ),
              if (errorText != null) ...[
                const SizedBox(height: 8),
                Text(
                  errorText!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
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
              key: const ValueKey('confirmAddStaff'),
              onPressed: () {
                final name = _nameController.text.trim();
                final username = _usernameController.text.trim();
                if (name.isEmpty || username.isEmpty) {
                  setDialogState(
                    () => errorText = 'Enter a name and username.',
                  );
                  return;
                }
                if (_staff.any(
                  (member) =>
                      member.username.toLowerCase() == username.toLowerCase(),
                )) {
                  setDialogState(
                    () => errorText = 'That username is already in use.',
                  );
                  return;
                }
                Navigator.pop(
                  dialogContext,
                  _StaffMember(
                    name: name,
                    username: username,
                    role: role,
                    modules: {
                      'Collect': true,
                      'Produce': false,
                      'Khata': false,
                    },
                  ),
                );
              },
              child: const Text('Add Staff'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || member == null) return;
    setState(() => _staff.add(member));
    _showMessage('${member.name} added for this session.');
  }

  Future<void> _editModules(_StaffMember member) async {
    final modules = Map<String, bool>.from(member.modules);
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Edit ${member.name} Modules'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final module in ['Collect', 'Produce', 'Khata'])
                CheckboxListTile(
                  key: ValueKey('module${member.username}$module'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(module),
                  value: modules[module] ?? false,
                  onChanged: (enabled) =>
                      setDialogState(() => modules[module] = enabled ?? false),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || saved != true) return;
    setState(() => member.modules = modules);
    _showMessage('${member.name} module access updated for this session.');
  }

  Future<void> _resetPassword(_StaffMember member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset Password?'),
        content: Text(
          'Reset the password for ${member.name}? They will need a new password to sign in.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: ValueKey('confirmResetPassword${member.username}'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Reset Password'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    _showMessage('Password reset requested for ${member.name}.');
  }

  void _setStaffActive(_StaffMember member, bool active) {
    setState(() => member.active = active);
    _showMessage(
      active
          ? '${member.name} access enabled for this session.'
          : '${member.name} access disabled immediately for this session.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F6),
      body: SafeArea(
        child: CustomPaint(
          painter: const _StaffDotPainter(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final panelWidth = math.min(constraints.maxWidth - 40, 440.0);
              final panelHeight = math.min(constraints.maxHeight - 50, 900.0);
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
                            '29 · Staff & Permissions',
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
        border: Border.all(color: _outline, width: 4),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
              children: [
                for (final member in _staff) ...[
                  _buildStaffCard(member),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 4),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    'Username + Password login managed by Owner — disabled users lose access immediately',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF78634C),
                      fontSize: 8,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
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
        padding: const EdgeInsets.fromLTRB(7, 4, 10, 4),
        child: Row(
          children: [
            IconButton(
              key: const ValueKey('staffPermissionsBack'),
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back, size: 16),
              color: _ink,
              tooltip: 'Back',
              visualDensity: VisualDensity.compact,
            ),
            const Expanded(
              child: Text(
                'Staff & Permissions',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(
              height: 32,
              child: ElevatedButton(
                key: const ValueKey('addStaff'),
                onPressed: _addStaff,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  shape: const StadiumBorder(),
                  elevation: 0,
                  textStyle: const TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('+ Add Staff'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStaffCard(_StaffMember member) {
    return Container(
      key: ValueKey('staffCard${member.username}'),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 7,
                    runSpacing: 4,
                    children: [
                      Text(
                        member.name,
                        style: const TextStyle(
                          color: _ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      _RoleBadge(role: member.role),
                    ],
                  ),
                ),
                if (member.isOwner)
                  Container(
                    width: 30,
                    height: 30,
                    decoration: const BoxDecoration(
                      color: Color(0xFFD5F5E8),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.verified_user_outlined,
                      color: _green,
                      size: 15,
                    ),
                  )
                else if (member.role == 'Staff' || !member.active)
                  SizedBox(
                    height: 27,
                    child: Switch(
                      key: ValueKey('staffActive${member.username}'),
                      value: member.active,
                      onChanged: (value) => _setStaffActive(member, value),
                      activeTrackColor: _green,
                      activeThumbColor: Colors.white,
                      inactiveTrackColor: const Color(0xFFD5DAD7),
                      inactiveThumbColor: Colors.white,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              member.isOwner
                  ? '${member.username} • Full Dairy & Controls\nAccess'
                  : '${member.username} • ${member.active ? 'Active' : 'Disabled'}',
              style: const TextStyle(color: _muted, fontSize: 9, height: 1.35),
            ),
            if (!member.isOwner) ...[
              const SizedBox(height: 7),
              Wrap(
                spacing: 5,
                runSpacing: 5,
                children: [
                  for (final module in ['Collect', 'Produce', 'Khata'])
                    _PermissionChip(
                      label: module,
                      enabled: member.modules[module] ?? false,
                      hidden:
                          module == 'Khata' &&
                          !(member.modules[module] ?? false),
                    ),
                  if (member.reversalRequested)
                    const _SimpleChip(
                      label: 'Reversal Req',
                      background: Color(0xFFDCE9FF),
                      foreground: Color(0xFF2457A6),
                    ),
                ],
              ),
            ],
            if (member.role == 'Staff') ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 9),
                child: Divider(height: 1, color: Color(0xFFE7E9E7)),
              ),
              Row(
                children: [
                  _CardAction(
                    key: ValueKey('resetPassword${member.username}'),
                    label: 'Reset Password',
                    onPressed: () => _resetPassword(member),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: SizedBox(
                      height: 14,
                      child: VerticalDivider(
                        width: 1,
                        color: Color(0xFFDCE1DE),
                      ),
                    ),
                  ),
                  _CardAction(
                    key: ValueKey('editModules${member.username}'),
                    label: 'Edit Modules',
                    onPressed: () => _editModules(member),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StaffMember {
  _StaffMember({
    required this.name,
    required this.username,
    required this.role,
    required this.modules,
    this.isOwner = false,
    this.reversalRequested = false,
  });

  final String name;
  final String username;
  final String role;
  final bool isOwner;
  bool active = true;
  Map<String, bool> modules;
  bool reversalRequested;
}

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.role});

  final String role;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (role) {
      'Owner' => (const Color(0xFFC9F4E2), const Color(0xFF0F7656)),
      'Manager' => (const Color(0xFFDCE9FF), const Color(0xFF2457A6)),
      _ => (const Color(0xFFD6E9DF), const Color(0xFF47765E)),
    };
    return _SimpleChip(
      label: role,
      background: background,
      foreground: foreground,
      compact: true,
    );
  }
}

class _PermissionChip extends StatelessWidget {
  const _PermissionChip({
    required this.label,
    required this.enabled,
    this.hidden = false,
  });

  final String label;
  final bool enabled;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    return _SimpleChip(
      label: hidden ? '$label Hidden' : '$label ${enabled ? 'ON' : 'OFF'}',
      background: enabled ? const Color(0xFFC9F4E2) : const Color(0xFFF0EDE9),
      foreground: enabled ? const Color(0xFF126947) : const Color(0xFF7E756B),
      showDot: !hidden,
      icon: hidden ? Icons.visibility_off_outlined : null,
    );
  }
}

class _SimpleChip extends StatelessWidget {
  const _SimpleChip({
    required this.label,
    required this.background,
    required this.foreground,
    this.compact = false,
    this.showDot = false,
    this.icon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final bool compact;
  final bool showDot;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 8,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 9, color: foreground),
            const SizedBox(width: 4),
          ],
          if (showDot) ...[
            Icon(Icons.circle, size: 5, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: compact ? 7 : 8,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _CardAction extends StatelessWidget {
  const _CardAction({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          label,
          style: const TextStyle(
            color: _StaffPermissionsScreenState._green,
            fontSize: 8,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _StaffDotPainter extends CustomPainter {
  const _StaffDotPainter();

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
