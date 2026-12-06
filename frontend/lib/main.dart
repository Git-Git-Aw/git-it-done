import 'package:flutter/material.dart';

import 'app_services.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/app_shell.dart';
import 'theme.dart';
import 'widgets/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The window opens at once with a loading screen; the saved data and the
  // login are prepared behind it.
  runApp(const AppBootstrap());
}

/// Prepares the app (saved data, login) and shows a loading screen meanwhile.
class AppBootstrap extends StatefulWidget {
  const AppBootstrap({super.key});

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    if (_failed) setState(() => _failed = false);
    try {
      await AppServices.init();
      if (!mounted) return;
      setState(() => _ready = true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_ready) return const GitInsideApp();
    return MaterialApp(
      title: 'Git-Inside',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: StartupScreen(failed: _failed, onRetry: _start),
    );
  }
}

/// The first screen, drawn exactly like the loading page in web/index.html,
/// so the web page shows one smooth loading screen and the Android app has the
/// same one. It also shows while the saved login is being checked. If the app
/// could not start, it shows a Try again button.
class StartupScreen extends StatelessWidget {
  const StartupScreen({super.key, this.failed = false, this.onRetry});

  final bool failed;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: nightGradient),
        width: double.infinity,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const DormBuilding(size: 120, bodyColor: Color(0xFF5A3626)),
                const SizedBox(height: 22),
                const Text(
                  'Git-Inside',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Dormitory Tenant and Landlord Management System',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 26),
                if (failed) ...[
                  const Text(
                    'The app could not start.',
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: onRetry,
                    child: const Text('Try again'),
                  ),
                ] else
                  const _SlideBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A short yellow bar that slides along a track while the app is loading.
class _SlideBar extends StatefulWidget {
  const _SlideBar();

  @override
  State<_SlideBar> createState() => _SlideBarState();
}

class _SlideBarState extends State<_SlideBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!MediaQuery.disableAnimationsOf(context)) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const trackWidth = 140.0;
    const barWidth = 63.0;
    final still = MediaQuery.disableAnimationsOf(context);
    return Container(
      width: trackWidth,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(4),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = Curves.easeInOut.transform(_controller.value);
            return Transform.translate(
              offset: Offset(still ? 0 : barWidth * (-1.1 + 3.5 * t), 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: still ? trackWidth : barWidth,
                  height: 4,
                  decoration: BoxDecoration(
                    color: lampAmber,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class GitInsideApp extends StatelessWidget {
  const GitInsideApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Git-Inside',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const AuthGate(),
    );
  }
}

/// Shows the login screen or the signed-in app, depending on the login state.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    AppServices.auth.restore();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppServices.auth,
      builder: (context, _) {
        final auth = AppServices.auth;
        if (auth.restoring) {
          return const StartupScreen();
        }
        final user = auth.user;
        if (user == null) {
          return const LoginScreen();
        }
        return AppShell(key: ValueKey(user.id), user: user);
      },
    );
  }
}
