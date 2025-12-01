import 'package:christmas_bingo/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';

class BingoSquare extends StatelessWidget {
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final String text;

  const BingoSquare({
    super.key,
    required this.isActive,
    required this.onTap,
    this.onLongPress,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        decoration: BoxDecoration(
          color: isActive ? Colors.green : Colors.red,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: borderRadius,
              offset: Offset(2, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(halfSpacing),
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
