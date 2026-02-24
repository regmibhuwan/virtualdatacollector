// ─────────────────────────────────────────────────────────────────────────────
// product_selector.dart – Grid of large cards for product selection.
// ─────────────────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import '../utils/constants.dart';

class ProductSelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelected;

  const ProductSelector({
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
            'PRODUCT',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 3.0,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: Products.all.length,
          itemBuilder: (context, index) {
            final name = Products.all[index];
            final isActive = name == selected;
            return GestureDetector(
              onTap: () => onSelected(name),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.primary
                      : AppColors.card,
                  borderRadius:
                      BorderRadius.circular(AppSizes.borderRadius),
                  border: Border.all(
                    color: isActive
                        ? AppColors.accent
                        : Colors.transparent,
                    width: 2,
                  ),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color:
                                AppColors.primary.withValues(alpha: 0.4),
                            blurRadius: 8,
                            spreadRadius: 1,
                          )
                        ]
                      : [],
                ),
                alignment: Alignment.center,
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text(
                  name,
                  style: TextStyle(
                    color: isActive ? Colors.white : AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight:
                        isActive ? FontWeight.bold : FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
