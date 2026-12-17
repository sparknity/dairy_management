import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class StaffSignInScreen extends StatefulWidget {
  const StaffSignInScreen({super.key});

  @override
  State<StaffSignInScreen> createState() => _StaffSignInScreenState();
}

class _StaffSignInScreenState extends State<StaffSignInScreen> {
  static const _green = Color(0xFF2E6B50);
  static const _ink = Color(0xFF202326);
  static const _muted = Color(0xFF596169);
  static const _page = Color(0xFFF7F8F6);
  static const _panel = Color(0xFFFCFAF9);

  final _formKey = GlobalKey<FormState>();
  final _pinFormKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _pinController = TextEditingController();

  bool _obscurePassword = true;
  String _language = 'EN';

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  void _submitSignIn() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Staff authentication is not connected yet.'),
        ),
      );
  }

  Future<void> _showPinUnlock() async {
    _pinController.clear();
    final pin = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quick Unlock with PIN'),
        content: Form(
          key: _pinFormKey,
          child: TextFormField(
            controller: _pinController,
            autofocus: true,
            obscureText: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 6,
            validator: (value) {
              if (value == null || value.length < 4) {
                return 'Enter your 4 to 6 digit PIN';
              }
              return null;
            },
            decoration: const InputDecoration(
              labelText: 'Staff PIN',
              counterText: '',
              prefixIcon: Icon(Icons.lock_outline),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (_pinFormKey.currentState!.validate()) {
                Navigator.pop(context, _pinController.text);
              }
            },
            child: const Text('Unlock'),
          ),
        ],
      ),
    );

    if (!mounted || pin == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('PIN authentication is not connected yet.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _page,
      body: SafeArea(
        child: CustomPaint(
          painter: _SignInDotPainter(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 26),
            child: Column(
              children: [
                const SizedBox(
                  height: 20,
                  child: Row(
                    children: [
                      Icon(Icons.devices_outlined, size: 15, color: _ink),
                      SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          '03 · Staff Sign-In',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Color(0xFF3D454A),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: _panel,
                      border: Border.all(color: const Color(0xFFD8DDDA)),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(9, 8, 9, 9),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildBrandHeader(),
                              SizedBox(height: constraints.maxHeight * 0.18),
                              const Text(
                                'Welcome Back',
                                style: TextStyle(
                                  color: _ink,
                                  fontSize: 17,
                                  height: 1.1,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 5),
                              const Text(
                                'Sign in with the username and password given by your dairy owner.',
                                style: TextStyle(
                                  color: _muted,
                                  fontSize: 9,
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 14),
                              _buildSignInForm(),
                              const SizedBox(height: 9),
                              _buildQuickUnlock(),
                              const Spacer(),
                              const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.lock_outline,
                                      size: 10,
                                      color: _green,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      'Works offline after first sign-in',
                                      style: TextStyle(
                                        color: _muted,
                                        fontSize: 8,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrandHeader() {
    return Row(
      children: [
        Container(
          width: 21,
          height: 21,
          decoration: const BoxDecoration(
            color: Color(0xFFDDF3EA),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const Icon(Icons.water_drop, color: _green, size: 12),
        ),
        const SizedBox(width: 7),
        const Flexible(
          child: Text(
            'DairyLedger',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _green,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const Spacer(),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final language in const ['EN', 'मराठी', 'हिंदी'])
                  InkWell(
                    onTap: () => setState(() => _language = language),
                    borderRadius: BorderRadius.circular(4),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: 3,
                      ),
                      child: Text(
                        language,
                        style: TextStyle(
                          color: _language == language ? _ink : _muted,
                          fontSize: 7,
                          fontWeight: _language == language
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSignInForm() {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 12, 11, 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _FieldLabel('Username'),
            const SizedBox(height: 4),
            _SignInInput(
              controller: _usernameController,
              hintText: 'Enter your username',
              icon: Icons.person_outline,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter your username';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            const _FieldLabel('Password'),
            const SizedBox(height: 4),
            _SignInInput(
              controller: _passwordController,
              hintText: 'Enter your password',
              icon: Icons.lock_outline,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submitSignIn(),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Enter your password';
                }
                return null;
              },
              suffix: IconButton(
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 30,
                  height: 30,
                ),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 13,
                  color: _muted,
                ),
                tooltip: _obscurePassword ? 'Show password' : 'Hide password',
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 30,
              child: ElevatedButton(
                onPressed: _submitSignIn,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _green,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
                child: const Text(
                  'Sign In',
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickUnlock() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: _showPinUnlock,
        borderRadius: BorderRadius.circular(9),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 9),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: const Color(0xFFDDF3EA),
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.fingerprint, color: _green, size: 15),
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quick Unlock with PIN',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Anand Patil • Synced 07:15 AM',
                      style: TextStyle(color: _muted, fontSize: 7),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, size: 15, color: _ink),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: _StaffSignInScreenState._ink,
        fontSize: 7,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

class _SignInInput extends StatelessWidget {
  const _SignInInput({
    required this.controller,
    required this.hintText,
    required this.icon,
    required this.validator,
    this.obscureText = false,
    this.textInputAction,
    this.onSubmitted,
    this.suffix,
  });

  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final String? Function(String?) validator;
  final bool obscureText;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      obscureText: obscureText,
      textInputAction: textInputAction,
      onFieldSubmitted: onSubmitted,
      style: const TextStyle(color: _StaffSignInScreenState._ink, fontSize: 9),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: _muted, fontSize: 9),
        prefixIcon: Icon(icon, size: 13, color: _StaffSignInScreenState._green),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 31,
          minHeight: 30,
        ),
        suffixIcon: suffix,
        isDense: true,
        filled: true,
        fillColor: const Color(0xFFF5F2F1),
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(7),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(7),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(
            color: _StaffSignInScreenState._green,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(7),
        ),
        errorStyle: const TextStyle(fontSize: 7, height: 1),
      ),
    );
  }
}

const _muted = Color(0xFF596169);

class _SignInDotPainter extends CustomPainter {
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
