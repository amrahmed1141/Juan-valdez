import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/order_flow_args.dart';
import '../../../data/models/order_model.dart';
import '../../../widgets/product_hero.dart';
import 'payment_step.dart';
import 'time_step.dart';

/// Step 5 — animated confirmation + scannable pickup QR code.
class ConfirmationStep extends StatefulWidget {
  const ConfirmationStep({
    super.key,
    required this.order,
    this.fulfillment = const OrderFlowArgs(items: []),
  });

  final OrderModel order;

  /// Dine in / Pick up choice (and table) made before the order flow.
  final OrderFlowArgs fulfillment;

  @override
  State<ConfirmationStep> createState() => _ConfirmationStepState();
}

class _ConfirmationStepState extends State<ConfirmationStep>
    with TickerProviderStateMixin {
  late final AnimationController _pulse;
  late final AnimationController _enter;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    HapticFeedback.mediumImpact();
  }

  @override
  void dispose() {
    _pulse.dispose();
    _enter.dispose();
    super.dispose();
  }

  Animation<double> _interval(double begin, double end) {
    return CurvedAnimation(
      parent: _enter,
      curve: Interval(begin, end, curve: Curves.easeOutCubic),
    );
  }

  Widget _reveal(double begin, double end, Widget child) {
    final anim = _interval(begin, end);
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.08),
          end: Offset.zero,
        ).animate(anim),
        child: child,
      ),
    );
  }

  String get _qrData {
    final o = widget.order;
    final items =
        o.items.map((i) => '${i.quantity}x ${i.product.name}').join(', ');
    return 'JUVA ORDER #${o.shortId} | ${o.store.name} | $items | ${o.formattedTotal} | ${widget.fulfillment.qrServicePayload}';
  }

  String get _timingLabel {
    final o = widget.order;
    final scheduled = o.scheduledFor;
    if (scheduled != null) {
      return 'Scheduled · ${formatSlotDay(scheduled)} ${formatSlotTime(scheduled)}';
    }
    return 'Now · Ready in ~${o.etaMinutes} min';
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
      physics: const BouncingScrollPhysics(),
      children: [
        _reveal(0.0, 0.55, _HeroCard(order: order, pulse: _pulse)),
        const SizedBox(height: 14),
        _reveal(0.15, 0.7, _StatusTrack(order: order)),
        const SizedBox(height: 14),
        _reveal(
          0.3,
          0.9,
          _QrCard(
            order: order,
            data: _qrData,
            entrance: _interval(0.35, 1.0),
          ),
        ),
        const SizedBox(height: 14),
        _reveal(
          0.45,
          1.0,
          _SummaryCard(
            order: order,
            timingLabel: _timingLabel,
            serviceLabel: widget.fulfillment.serviceLabel,
            isDineIn: widget.fulfillment.isDineIn,
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.order, required this.pulse});

  final OrderModel order;
  final Animation<double> pulse;

  @override
  Widget build(BuildContext context) {
    final ready = order.status == OrderStatus.ready ||
        order.status == OrderStatus.completed;
    final accent = ready ? const Color(0xFF2E7D32) : AppColors.brandRed;
    final imagePath = order.primaryImagePath;

    final title = switch (order.status) {
      OrderStatus.placed => 'Order confirmed',
      OrderStatus.preparing => 'Preparing your order',
      OrderStatus.ready => 'Ready for pickup',
      OrderStatus.completed => 'Enjoy your order',
    };
    final subtitle = switch (order.status) {
      OrderStatus.placed => 'We’ve sent your order to ${order.store.name}.',
      OrderStatus.preparing =>
        'Your barista is on it · ready in ~${order.etaMinutes} min',
      OrderStatus.ready => 'Show your QR code at the counter.',
      OrderStatus.completed => 'Thank you for choosing JUVA.',
    };

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 22),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: AppTheme.softShadowLight,
      ),
      child: Column(
        children: [
          AnimatedBuilder(
            animation: pulse,
            builder: (context, _) {
              final t = Curves.easeInOut.transform(pulse.value);
              return SizedBox(
                width: 140,
                height: 140,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 116 + t * 22,
                      height: 116 + t * 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent.withValues(alpha: 0.08 + t * 0.08),
                      ),
                    ),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.6, end: 1),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeOutBack,
                      builder: (context, scale, child) =>
                          Transform.scale(scale: scale, child: child),
                      child: Container(
                        width: 112,
                        height: 112,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: order.primaryPastelColor ??
                              accent.withValues(alpha: 0.15),
                          boxShadow: [
                            BoxShadow(
                              color: accent.withValues(alpha: 0.26),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(14),
                        child: imagePath != null
                            ? ProductHero(
                                tag: 'order_flow_${order.heroTag}',
                                imagePath: imagePath,
                              )
                            : Icon(Icons.local_cafe_rounded,
                                color: accent, size: 40),
                      ),
                    ),
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.elasticOut,
                        builder: (context, scale, child) =>
                            Transform.scale(scale: scale, child: child),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF2E7D32),
                            border:
                                Border.all(color: AppColors.white, width: 2.5),
                          ),
                          child: const Icon(Icons.check_rounded,
                              color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            child: Text(
              title,
              key: ValueKey(title),
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 6),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            child: Text(
              subtitle,
              key: ValueKey(subtitle),
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: order.progress),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: AppColors.progressTrack,
                  color: ready ? const Color(0xFF2E7D32) : AppColors.brandRed,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusTrack extends StatelessWidget {
  const _StatusTrack({required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    const steps = ['Confirmed', 'Preparing', 'Ready'];
    final active = order.statusStep.clamp(0, 2);

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppTheme.softShadowLight,
      ),
      child: Row(
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0)
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  height: 3,
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(
                    color: i <= active
                        ? AppColors.brandRed
                        : AppColors.progressTrack,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < active
                        ? AppColors.brandRed
                        : (i == active
                            ? AppColors.white
                            : AppColors.progressTrack),
                    border: Border.all(
                      color: i <= active
                          ? AppColors.brandRed
                          : AppColors.progressTrack,
                      width: 2,
                    ),
                  ),
                  child: i < active
                      ? const Icon(Icons.check_rounded,
                          size: 16, color: Colors.white)
                      : Center(
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i == active
                                  ? AppColors.brandRed
                                  : AppColors.navInactive,
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 6),
                Text(
                  steps[i],
                  style: GoogleFonts.nunito(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: i <= active
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _QrCard extends StatelessWidget {
  const _QrCard({
    required this.order,
    required this.data,
    required this.entrance,
  });

  final OrderModel order;
  final String data;
  final Animation<double> entrance;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.brandRed.withValues(alpha: 0.14)),
        boxShadow: AppTheme.softShadowLight,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.qr_code_2_rounded,
                  size: 18, color: AppColors.brandRed),
              const SizedBox(width: 6),
              Text(
                'PICKUP QR CODE',
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: AppColors.brandRed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ScaleTransition(
            scale: Tween<double>(begin: 0.85, end: 1).animate(
              CurvedAnimation(parent: entrance, curve: Curves.easeOutBack),
            ),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.divider),
              ),
              child: QrImageView(
                data: data,
                version: QrVersions.auto,
                size: 188,
                gapless: true,
                backgroundColor: Colors.white,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: AppColors.dark,
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: AppColors.dark,
                ),
                semanticsLabel: 'Order QR code',
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Show this QR at the counter',
            style: GoogleFonts.nunito(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Order #${order.shortId} · ${order.store.name}',
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.order,
    required this.timingLabel,
    required this.serviceLabel,
    required this.isDineIn,
  });

  final OrderModel order;
  final String timingLabel;
  final String serviceLabel;
  final bool isDineIn;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppTheme.softShadowLight,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.brandRed.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isDineIn
                        ? Icons.table_restaurant_rounded
                        : Icons.local_cafe_rounded,
                    size: 15,
                    color: AppColors.brandRed,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    serviceLabel,
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.brandRed,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            isDineIn ? 'CAFÉ' : 'PICKUP AT',
            style: GoogleFonts.nunito(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            order.store.name,
            style: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          if (order.store.address.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              order.store.address,
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.schedule_rounded,
                  size: 15, color: AppColors.brandRed),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  timingLabel,
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandRed,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          ...order.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: item.product.pastelColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Image.asset(
                      item.product.imagePath,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${item.quantity}× ${item.product.name}',
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    'EGP ${item.lineTotal.toStringAsFixed(0)}',
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          const SizedBox(height: 10),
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
                order.formattedTotal,
                style: GoogleFonts.nunito(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            paidWithLabel(order.payment),
            style: GoogleFonts.nunito(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
