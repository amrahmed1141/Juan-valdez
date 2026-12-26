import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/cart_item_model.dart';
import '../../../data/models/order_model.dart';
import '../../../data/models/store_model.dart';

String paymentMethodLabel(PaymentMethod method) {
  switch (method) {
    case PaymentMethod.applePay:
      return 'Apple Pay';
    case PaymentMethod.visa:
    case PaymentMethod.masterCard:
      return 'Credit / Debit Card';
    case PaymentMethod.payPal:
      return 'PayPal';
    case PaymentMethod.cash:
      return 'Pay at Café';
  }
}

String paidWithLabel(PaymentMethod method) {
  switch (method) {
    case PaymentMethod.applePay:
      return AppStrings.paidWithApplePay;
    case PaymentMethod.visa:
    case PaymentMethod.masterCard:
      return 'Paid with Card';
    case PaymentMethod.payPal:
      return AppStrings.paidWithPayPal;
    case PaymentMethod.cash:
      return 'Pay at the counter when you pick up';
  }
}

/// Step 4 — order review + payment method.
class PaymentStep extends StatelessWidget {
  const PaymentStep({
    super.key,
    required this.items,
    required this.store,
    required this.timingLabel,
    required this.payment,
    required this.onPaymentChanged,
    required this.onEditCafe,
    required this.onEditTime,
    this.serviceLabel = 'Pick up',
    this.isDineIn = false,
  });

  final List<CartItemModel> items;
  final StoreModel store;

  /// "Dine in · Table 4" or "Pick up".
  final String serviceLabel;
  final bool isDineIn;
  final String timingLabel;
  final PaymentMethod payment;
  final ValueChanged<PaymentMethod> onPaymentChanged;
  final VoidCallback onEditCafe;
  final VoidCallback onEditTime;

  double get _total => items.fold(0.0, (sum, i) => sum + i.lineTotal);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
      physics: const BouncingScrollPhysics(),
      children: [
        Text(
          'Review & pay',
          style: GoogleFonts.nunito(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Check your order details before paying.',
          style: GoogleFonts.nunito(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: AppTheme.softShadowLight,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ServiceRow(label: serviceLabel, isDineIn: isDineIn),
              const SizedBox(height: 12),
              _InfoRow(
                icon: Icons.storefront_rounded,
                label: isDineIn ? 'CAFÉ' : 'PICKUP AT',
                value: store.name,
                detail: store.address,
                onEdit: onEditCafe,
              ),
              const SizedBox(height: 12),
              _InfoRow(
                icon: Icons.schedule_rounded,
                label: 'TIME',
                value: timingLabel,
                onEdit: onEditTime,
              ),
              const SizedBox(height: 14),
              const Divider(height: 1),
              const SizedBox(height: 14),
              Text(
                'YOUR ORDER',
                style: GoogleFonts.nunito(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: item.product.pastelColor,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.all(4),
                        child: Image.asset(
                          item.product.imagePath,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${item.quantity}× ${item.product.name}',
                          style: GoogleFonts.nunito(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        'EGP ${item.lineTotal.toStringAsFixed(0)}',
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    AppStrings.totalAmount,
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'EGP ${_total.toStringAsFixed(0)}',
                    style: GoogleFonts.nunito(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.brandRed,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Text(
              'PAYMENT METHOD',
              style: GoogleFonts.nunito(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            const Icon(Icons.lock_rounded,
                size: 13, color: AppColors.textSecondary),
            const SizedBox(width: 4),
            Text(
              'SECURE',
              style: GoogleFonts.nunito(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _PaymentCard(
          icon: Icons.apple_rounded,
          title: 'Apple Pay',
          subtitle: 'Fast & secure',
          selected: payment == PaymentMethod.applePay,
          onTap: () => onPaymentChanged(PaymentMethod.applePay),
        ),
        const SizedBox(height: 10),
        _PaymentCard(
          icon: Icons.credit_card_rounded,
          title: 'Credit / Debit Card',
          subtitle: 'Visa · Mastercard •••• 8463',
          selected: payment == PaymentMethod.visa,
          onTap: () => onPaymentChanged(PaymentMethod.visa),
        ),
        const SizedBox(height: 10),
        _PaymentCard(
          icon: Icons.storefront_rounded,
          title: 'Pay at Café',
          subtitle: 'Pay at the counter when you pick up',
          selected: payment == PaymentMethod.cash,
          onTap: () => onPaymentChanged(PaymentMethod.cash),
        ),
      ],
    );
  }
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow({required this.label, required this.isDineIn});

  final String label;
  final bool isDineIn;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.pastelCream,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            isDineIn
                ? Icons.table_restaurant_rounded
                : Icons.local_cafe_rounded,
            size: 20,
            color: AppColors.brandRed,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SERVICE',
                style: GoogleFonts.nunito(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                label,
                style: GoogleFonts.nunito(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onEdit,
    this.detail = '',
  });

  final IconData icon;
  final String label;
  final String value;
  final String detail;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.pastelCream,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, size: 20, color: AppColors.brandRed),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.nunito(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.nunito(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              if (detail.isNotEmpty)
                Text(
                  detail,
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
        TextButton(
          onPressed: onEdit,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.brandRed,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            minimumSize: const Size(0, 36),
          ),
          child: Text(
            'Edit',
            style: GoogleFonts.nunito(
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: selected ? AppColors.brandRed : AppColors.divider,
          width: selected ? 1.8 : 1,
        ),
        boxShadow: selected ? AppTheme.softShadowLight : const [],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color:
                        selected ? AppColors.brandRed : AppColors.pastelCream,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    icon,
                    color: selected ? Colors.white : AppColors.brandRed,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.nunito(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? AppColors.brandRed : Colors.transparent,
                    border: Border.all(
                      color: selected
                          ? AppColors.brandRed
                          : AppColors.storyBorderInactive,
                      width: 1.6,
                    ),
                  ),
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 220),
                    scale: selected ? 1 : 0,
                    child: const Icon(Icons.check_rounded,
                        size: 15, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
