// ─────────────────────────────────────────────────────────────────────────────
// customer_selector.dart – Large coloured cards for customer selection.
// ─────────────────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import '../utils/constants.dart';

class CustomerSelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelected;

  const CustomerSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'CUSTOMER',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ),
        Row(
          children: Customers.all.map((name) {
            final isActive = name == selected;
            final color = Customers.colorFor(name);
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: GestureDetector(
                  onTap: () => onSelected(name),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 70,
                    decoration: BoxDecoration(
                      color: isActive ? color : color.withValues(alpha: 0.2),
                      borderRadius:
                          BorderRadius.circular(AppSizes.borderRadius),
                      border: Border.all(
                        color: isActive ? Colors.white : Colors.transparent,
                        width: 3,
                      ),
                      boxShadow: isActive
                          ? [
                              BoxShadow(
                                color: color.withValues(alpha: 0.5),
                                blurRadius: 12,
                                spreadRadius: 1,
                              )
                            ]
                          : [],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      name,
                      style: TextStyle(
                        color: isActive ? Colors.white : color,
                        fontSize: AppFonts.button,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
