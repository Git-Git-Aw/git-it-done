import 'package:flutter/material.dart';

import '../../theme.dart';
import '../../widgets/common.dart';

/// The same look as the login page, for Register and Forgot password.
class AuthLayout extends StatelessWidget {
  const AuthLayout({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  Widget _brand({required double logo, required double name}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LogoTile(size: logo),
        const SizedBox(height: 12),
        Text(
          'Git-Inside',
          style: TextStyle(color: Colors.white, fontSize: name, fontWeight: FontWeight.w800),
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

  Widget _content(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Back to login'),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(
            fontFamily: displayFont,
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: inkDark,
          ),
        ),
        const SizedBox(height: 16),
        child,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SelectionArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 900) {
              return Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Container(
                      decoration: const BoxDecoration(gradient: brandGradient),
                      child: Column(
                        children: [
                          Expanded(child: Center(child: _brand(logo: 84, name: 36))),
                          if (constraints.maxHeight >= 520)
                            const SizedBox(
                              width: double.infinity,
                              height: 130,
                              child: DormSkyline(),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Container(
                      color: pageBackground,
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(32),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 400),
                            child: _content(context),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }
            return Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(gradient: brandGradient),
              child: SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _brand(logo: 64, name: 28),
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(radiusL + 4),
                            ),
                            child: _content(context),
                          ),
                        ],
                      ),
                    ),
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
