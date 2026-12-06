import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../api/api_client.dart';
import '../../app_services.dart';
import '../../theme.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';
import '../chat/chat_screens.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _hidePassword = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await AppServices.auth.login(_email.text, _password.text);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// In the email field, Arrow Down moves to the password field.
  KeyEventResult _emailKeys(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.arrowDown) {
      FocusScope.of(context).nextFocus();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// In the password field, Arrow Up goes back to the email field.
  KeyEventResult _passwordKeys(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.arrowUp) {
      FocusScope.of(context).previousFocus();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _fill(String email, String password) {
    _email.text = email;
    _password.text = password;
  }

  /// The three real features shown on the brand panel (wide screens).
  static const List<(IconData, String, String)> _highlights = [
    (
      Icons.smart_toy_outlined,
      'AI Dorm Manager',
      'Ask questions and get help in one chat, for tenants, landlords and visitors.',
    ),
    (
      Icons.receipt_long_outlined,
      'Payments you can follow',
      'Upload a receipt photo, the landlord confirms it, and the status updates.',
    ),
    (
      Icons.build_circle_outlined,
      'Maintenance with urgency',
      'Report a problem with a photo and see its progress until it is resolved.',
    ),
  ];

  Widget _brandHeader({required bool compact}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LogoTile(size: compact ? 64 : 84),
        SizedBox(height: compact ? 10 : 16),
        Text(
          'Git-Inside',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: compact ? 28 : 36,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Dormitory Tenant and Landlord Management System',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70),
        ),
      ],
    );
  }

  Widget _highlightCard((IconData, String, String) h, {required bool short}) {
    return Container(
      padding: EdgeInsets.all(short ? 10 : 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(radiusM + 2),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: short ? 36 : 44,
            height: short ? 36 : 44,
            decoration: BoxDecoration(
              color: lampAmber.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(h.$1, color: lampAmber, size: short ? 20 : 24),
          ),
          SizedBox(width: short ? 12 : 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  h.$2,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: short ? 15 : 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  h.$3,
                  style: TextStyle(
                    color: Colors.white70,
                    height: 1.3,
                    fontSize: short ? 13 : 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The brown panel on the left. On a short window everything gets a little
  /// smaller, so all three cards fit without scrolling. The skyline sits under
  /// the text, never behind it.
  Widget _brandPanel() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final short = constraints.maxHeight < 720;
        final skylineHeight =
            constraints.maxHeight < 520 ? 0.0 : (short ? 90.0 : 130.0);
        return Container(
          decoration: const BoxDecoration(gradient: brandGradient),
          child: Stack(
            children: [
              Positioned(
                right: -80,
                top: -80,
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
              ),
              Positioned(
                left: -60,
                bottom: -90,
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.07),
                  ),
                ),
              ),
              Positioned.fill(
                child: Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(40, short ? 20 : 32, 40, 12),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 480),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    LogoTile(size: short ? 44 : 52),
                                    const SizedBox(width: 14),
                                    Text(
                                      'Git-Inside',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: short ? 28 : 32,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: short ? 14 : 24),
                                Text(
                                  'Run your dorm with less stress.',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontFamily: displayFont,
                                    fontSize: short ? 30 : 38,
                                    fontWeight: FontWeight.w700,
                                    height: 1.15,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                                SizedBox(height: short ? 16 : 28),
                                for (final h in _highlights) ...[
                                  _highlightCard(h, short: short),
                                  SizedBox(height: short ? 8 : 12),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (skylineHeight > 0)
                      SizedBox(height: skylineHeight, child: const DormSkyline()),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildForm(ThemeData theme, {required bool showTitle}) {
    final notice = AppServices.auth.notice;
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showTitle) ...[
            Text(
              'Welcome back',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontFamily: displayFont,
                fontWeight: FontWeight.w700,
                color: inkDark,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Log in to your Git-Inside account.',
              style: TextStyle(color: inkSoft),
            ),
            const SizedBox(height: 20),
          ],
          if (notice != null) ...[
            Text(notice, style: TextStyle(color: theme.colorScheme.primary)),
            const SizedBox(height: 12),
          ],
          Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: _emailKeys,
            child: TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              decoration: fieldDecoration('Email', icon: Icons.email_outlined),
              validator: (v) => isValidEmail(v ?? '') ? null : 'Enter a valid email',
              onFieldSubmitted: (_) => FocusScope.of(context).nextFocus(),
            ),
          ),
          const SizedBox(height: 12),
          Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: _passwordKeys,
            child: TextFormField(
            controller: _password,
            obscureText: _hidePassword,
            decoration: fieldDecoration(
              'Password',
              icon: Icons.lock_outline,
              suffix: IconButton(
                tooltip: _hidePassword ? 'Show password' : 'Hide password',
                icon: Icon(_hidePassword ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => _hidePassword = !_hidePassword),
              ),
            ),
            validator: (v) => (v == null || v.isEmpty) ? 'Enter your password' : null,
            onFieldSubmitted: (_) => _submit(),
          ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: _LinkText(
              text: 'Forgot password?',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ForgotPasswordScreen(),
                ),
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
          ],
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: brandDeep,
              shape: const StadiumBorder(),
            ),
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Log in'),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('New tenant? ', style: TextStyle(color: inkSoft)),
              _LinkText(
                text: 'Create an account',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const RegisterScreen(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              shape: const StadiumBorder(),
            ),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const VisitorChatScreen()),
            ),
            icon: const Icon(Icons.chat_bubble_outline),
            label: const Text('Ask about the dorm'),
          ),
          if (kDebugMode) ...[
            const SizedBox(height: 8),
            const Text(
              'Demo accounts (development only)',
              textAlign: TextAlign.center,
              style: TextStyle(color: inkSoft, fontSize: 12),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: () => _fill('landlord@gitinside.test', 'Landlord123!'),
                  child: const Text('Fill landlord'),
                ),
                TextButton(
                  onPressed: () => _fill('ana@gitinside.test', 'Tenant123!'),
                  child: const Text('Fill tenant'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SelectionArea(
        child: LayoutBuilder(
        builder: (context, constraints) {
          // Wide screen: brand panel on the left, form on the right.
          if (constraints.maxWidth >= 900) {
            return Row(
              children: [
                Expanded(flex: 5, child: _brandPanel()),
                Expanded(
                  flex: 4,
                  child: Container(
                    color: pageBackground,
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(32),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 400),
                          child: _buildForm(theme, showTitle: true),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }
          // Phone and small windows: one column. It scrolls only when the
          // screen is too short to show everything.
          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(gradient: brandGradient),
            child: Stack(
              children: [
                Positioned(
                  right: -90,
                  top: -90,
                  child: Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                ),
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 260,
                  child: DormSkyline(),
                ),
                SafeArea(
              child: LayoutBuilder(
                builder: (context, inner) => SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: inner.maxHeight > 32 ? inner.maxHeight - 32 : 0.0,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _brandHeader(compact: true),
                            const SizedBox(height: 18),
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(radiusL + 4),
                              ),
                              child: _buildForm(theme, showTitle: false),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
              ],
            ),
          );
        },
        ),
      ),
    );
  }
}

/// A text link in the brand copper. It gets an underline when the mouse is
/// over it, and it can be reached with the Tab key.
class _LinkText extends StatefulWidget {
  const _LinkText({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  State<_LinkText> createState() => _LinkTextState();
}

class _LinkTextState extends State<_LinkText> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.onTap,
      onHover: (value) => setState(() => _hover = value),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Text(
          widget.text,
          style: TextStyle(
            color: brandPurple,
            fontWeight: FontWeight.w700,
            decoration: _hover ? TextDecoration.underline : TextDecoration.none,
            decorationColor: brandPurple,
          ),
        ),
      ),
    );
  }
}
