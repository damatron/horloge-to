import 'package:flutter/material.dart';

class GrandEcranView extends StatelessWidget {
  final String toTimeStr;
  final String stdTimeStr;
  final int dayOfYear;
  final VoidCallback onOpenSettings;

  const GrandEcranView({
    super.key,
    required this.toTimeStr,
    required this.stdTimeStr,
    required this.dayOfYear,
    required this.onOpenSettings,
  });

  static const Color _bgColor = Color(0xFF181A18);
  static const Color _accentGreen = Color(0xFF00E68A);
  static const Color _buttonTextColor = Color(0xFF061812);
  static const Color _labelColor = Color(0xFFD0D4D0);
  static const Color _mutedColor = Color(0xFF7D827D);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'HORLOGE À TEMPS ORGANIQUE (TO)',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _accentGreen,
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.5,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Heure To :',
                    style: TextStyle(
                      color: _labelColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    toTimeStr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 78,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'monospace',
                      fontFamilyFallback: ['Consolas', 'Courier New', 'monospace'],
                      letterSpacing: 6,
                    ),
                  ),
                  const SizedBox(height: 36),
                  const Text(
                    'Heure Standard Système :',
                    style: TextStyle(
                      color: _labelColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    stdTimeStr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: _accentGreen,
                      fontSize: 36,
                      fontWeight: FontWeight.w400,
                      fontFamily: 'monospace',
                      fontFamilyFallback: ['Consolas', 'Courier New', 'monospace'],
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Jour de l\'année : $dayOfYear',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: _mutedColor,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 44,
                child: FilledButton.icon(
                  onPressed: onOpenSettings,
                  style: FilledButton.styleFrom(
                    backgroundColor: _accentGreen,
                    foregroundColor: _buttonTextColor,
                    disabledBackgroundColor: _accentGreen,
                    disabledForegroundColor: _buttonTextColor,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  icon: const Icon(Icons.settings, size: 18),
                  label: const Text(
                    'Paramètres Solaires & Alarmes',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
