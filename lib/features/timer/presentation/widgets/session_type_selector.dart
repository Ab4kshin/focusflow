import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/session.dart';

class SessionTypeSelector extends StatelessWidget {
  final SessionType currentType;
  final Function(SessionType) onTypeChanged;

  const SessionTypeSelector({
    super.key,
    required this.currentType,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? AppColors.surfaceLight
            : AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTypeButton(
              context,
              SessionType.focus,
              'Focus',
              Icons.psychology_outlined,
              AppColors.focusColor,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildTypeButton(
              context,
              SessionType.shortBreak,
              'Short Break',
              Icons.coffee_outlined,
              AppColors.shortBreakColor,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildTypeButton(
              context,
              SessionType.longBreak,
              'Long Break',
              Icons.spa_outlined,
              AppColors.longBreakColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeButton(
    BuildContext context,
    SessionType type,
    String label,
    IconData icon,
    Color color,
  ) {
    final isSelected = currentType == type;

    return GestureDetector(
      onTap: () => onTypeChanged(type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: isSelected
                  ? Colors.white
                  : Theme.of(context).brightness == Brightness.light
                      ? AppColors.textSecondaryLight
                      : AppColors.textSecondaryDark,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected
                    ? Colors.white
                    : Theme.of(context).brightness == Brightness.light
                        ? AppColors.textSecondaryLight
                        : AppColors.textSecondaryDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
