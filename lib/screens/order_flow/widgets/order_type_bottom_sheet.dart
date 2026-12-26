import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/order_flow_args.dart';

/// Shows the "How would you like it?" sheet.
///
/// Returns [OrderFulfillmentType.dineIn], [OrderFulfillmentType.pickup],
/// or null if the customer dismissed the sheet.
Future<OrderFulfillmentType?> showOrderTypeBottomSheet({
  required BuildContext context,
  String subtitle = 'JUVA · Choose how you\'d like to receive your order',
}) {
  return showModalBottomSheet<OrderFulfillmentType>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.dark.withValues(alpha: 0.35),
    builder: (_) => OrderTypeBottomSheet(subtitle: subtitle),
  );
}

/// Fulfillment choice sheet: Dine in (choose a table) or Pick up.
class OrderTypeBottomSheet extends StatelessWidget {
  const OrderTypeBottomSheet({super.key, required this.subtitle});

  final String subtitle;

  void _choose(BuildContext context, OrderFulfillmentType type) {
    HapticFeedback.selectionClick();
    Navigator.of(context).pop(type);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: EdgeInsets.fromLTRB(22, 12, 22, 22 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.taupe.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 26),
          Text(
            'How would you like it?',
            style: GoogleFonts.nunito(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: AppColors.brandPrimary,
              height: 1.15,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: GoogleFonts.nunito(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 22),
          _OrderTypeCard(
            icon: const _SideTableIcon(),
            title: 'Dine in',
            subtitle: 'Choose your table',
            onTap: () => _choose(context, OrderFulfillmentType.dineIn),
          ),
          const SizedBox(height: 14),
          _OrderTypeCard(
            icon: const _TakeawayCupIcon(),
            title: 'Pick up',
            subtitle: 'Order and track it',
            onTap: () => _choose(context, OrderFulfillmentType.pickup),
          ),
        ],
      ),
    );
  }
}

class _OrderTypeCard extends StatefulWidget {
  const _OrderTypeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Widget icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  State<_OrderTypeCard> createState() => _OrderTypeCardState();
}

class _OrderTypeCardState extends State<_OrderTypeCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.975 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.dark.withValues(alpha: 0.06),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onTapDown: (_) => _setPressed(true),
            onTapUp: (_) => _setPressed(false),
            onTapCancel: () => _setPressed(false),
            splashColor: AppColors.brandPrimary.withValues(alpha: 0.06),
            highlightColor: AppColors.brandPrimary.withValues(alpha: 0.03),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 20, 22),
              child: Row(
                children: [
                  SizedBox(width: 52, height: 52, child: widget.icon),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: GoogleFonts.nunito(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandPrimary,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.subtitle,
                          style: GoogleFonts.nunito(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Side-view table: thick top with two legs (matches the design).
class _SideTableIcon extends StatelessWidget {
  const _SideTableIcon();

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(
        painter: _SideTablePainter(AppColors.brandPrimary));
  }
}

class _SideTablePainter extends CustomPainter {
  const _SideTablePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()..color = color;

    // Table top.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.04, h * 0.30, w * 0.92, h * 0.13),
        Radius.circular(h * 0.03),
      ),
      paint,
    );
    // Legs, slightly splayed.
    final legW = w * 0.085;
    Path leg(double topX, double bottomX) {
      return Path()
        ..moveTo(topX, h * 0.43)
        ..lineTo(topX + legW, h * 0.43)
        ..lineTo(bottomX + legW, h * 0.78)
        ..lineTo(bottomX, h * 0.78)
        ..close();
    }

    canvas.drawPath(leg(w * 0.20, w * 0.15), paint);
    canvas.drawPath(leg(w * 0.72, w * 0.77), paint);
  }

  @override
  bool shouldRepaint(covariant _SideTablePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Takeaway cup with a lid.
class _TakeawayCupIcon extends StatelessWidget {
  const _TakeawayCupIcon();

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(
      painter: _TakeawayCupPainter(AppColors.brandPrimary),
    );
  }
}

class _TakeawayCupPainter extends CustomPainter {
  const _TakeawayCupPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.075
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = color;

    // Lid knob.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.40, h * 0.08, w * 0.20, h * 0.08),
        Radius.circular(w * 0.03),
      ),
      fill,
    );
    // Lid.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.20, h * 0.17, w * 0.60, h * 0.13),
        Radius.circular(w * 0.05),
      ),
      fill,
    );
    // Cup body (outlined, slightly tapered).
    final body = Path()
      ..moveTo(w * 0.25, h * 0.36)
      ..lineTo(w * 0.75, h * 0.36)
      ..lineTo(w * 0.68, h * 0.90)
      ..quadraticBezierTo(w * 0.675, h * 0.93, w * 0.64, h * 0.93)
      ..lineTo(w * 0.36, h * 0.93)
      ..quadraticBezierTo(w * 0.325, h * 0.93, w * 0.32, h * 0.90)
      ..close();
    canvas.drawPath(body, stroke);
  }

  @override
  bool shouldRepaint(covariant _TakeawayCupPainter oldDelegate) =>
      oldDelegate.color != color;
}
