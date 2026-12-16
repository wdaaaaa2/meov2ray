import 'package:flutter/material.dart';

class ConnectButton extends StatelessWidget {
  final bool connected;
  final VoidCallback onTap;

  const ConnectButton({
    super.key,
    required this.connected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = connected ? scheme.tertiary : scheme.primary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
        width: 180,
        height: 180,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0.7)],
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.45),
              blurRadius: connected ? 50 : 24,
              spreadRadius: connected ? 8 : 2,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Icon(
                connected
                    ? Icons.shield_rounded
                    : Icons.power_settings_new_rounded,
                key: ValueKey(connected),
                size: 56,
                color: scheme.onPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              connected ? 'متصل' : 'اتصال',
              style: TextStyle(
                color: scheme.onPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
