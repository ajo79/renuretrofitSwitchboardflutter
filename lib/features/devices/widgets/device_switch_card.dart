import 'package:flutter/material.dart';

class DeviceSwitchCard extends StatelessWidget {
  const DeviceSwitchCard({
    super.key,
    required this.iconAsset,
    required this.title,
    required this.value,
    required this.animateIn,
    required this.delayIndex,
    required this.isOnline,
    required this.onChanged,
  });

  final String iconAsset;
  final String title;
  final bool value;
  final bool animateIn;
  final int delayIndex;
  final bool isOnline;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final Duration baseDuration = Duration(
      milliseconds: 360 + (delayIndex * 55),
    );

    return AnimatedOpacity(
      duration: baseDuration,
      curve: Curves.easeOut,
      opacity: animateIn ? 1 : 0,
      child: AnimatedSlide(
        duration: baseDuration,
        curve: Curves.easeOutCubic,
        offset: animateIn ? Offset.zero : const Offset(0, 0.12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                Colors.white,
                value
                    ? const Color(0xFFF4FAFF)
                    : Colors.white.withValues(alpha: 0.95),
              ],
            ),
            border: Border.all(
              color: isOnline
                  ? const Color(0x3A3175D7)
                  : const Color(0x14A0A9B5),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                blurRadius: value ? 20 : 12,
                spreadRadius: value ? 1 : 0,
                offset: const Offset(0, 8),
                color: value
                    ? const Color(0x24295FC0)
                    : const Color(0x12000000),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                AnimatedScale(
                  duration: const Duration(milliseconds: 200),
                  scale: value ? 1.06 : 1.0,
                  child: Image.asset(
                    iconAsset,
                    width: 54,
                    height: 54,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111111),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      'OFF',
                      style: TextStyle(
                        color: value
                            ? const Color(0xFF9AA5B2)
                            : const Color(0xFF5A6675),
                      ),
                    ),
                    Switch(
                      value: value,
                      onChanged: isOnline ? onChanged : null,
                    ),
                    Text(
                      'ON',
                      style: TextStyle(
                        color: value
                            ? const Color(0xFF1D7B31)
                            : const Color(0xFF9AA5B2),
                        fontWeight: value ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
