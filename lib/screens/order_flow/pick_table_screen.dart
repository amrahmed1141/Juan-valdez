import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../app/routes/app_routes.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/order_flow_args.dart';

/// Dine-in only: the customer taps the table they're sitting at,
/// then continues into the normal 5-step order flow.
class PickTableScreen extends StatefulWidget {
  const PickTableScreen({super.key, required this.args});

  final OrderFlowArgs args;

  @override
  State<PickTableScreen> createState() => _PickTableScreenState();
}

class _PickTableScreenState extends State<PickTableScreen> {
  static const int _tableCount = 9;

  /// Demo occupancy — matches the design (Tables 2, 6 and 7 are taken).
  static const Set<int> _takenTables = {2, 6, 7};

  /// Pre-selected so the demo is one tap away from confirming.
  int? _selected = 4;

  void _onTableTap(int table) {
    if (_takenTables.contains(table)) {
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Table $table is taken — please pick a free table.',
              style: GoogleFonts.nunito(fontWeight: FontWeight.w700),
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.textPrimary,
            duration: const Duration(milliseconds: 1600),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            margin: const EdgeInsets.all(16),
          ),
        );
      return;
    }
    if (_selected == table) return;
    HapticFeedback.selectionClick();
    setState(() => _selected = table);
  }

  void _confirm() {
    final table = _selected;
    if (table == null) return;
    HapticFeedback.lightImpact();
    Navigator.of(context).pushNamed(
      AppRoutes.orderFlow,
      arguments: widget.args.copyWith(
        fulfillmentType: OrderFulfillmentType.dineIn,
        tableNumber: table,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final selected = _selected;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 20, 0),
              child: IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                tooltip: 'Back',
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 22,
                  color: AppColors.brandPrimary,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pick your table',
                    style: GoogleFonts.nunito(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: AppColors.brandPrimary,
                      height: 1.15,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tap the table you’re sitting at',
                    style: GoogleFonts.nunito(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
                physics: const BouncingScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.84,
                ),
                itemCount: _tableCount,
                itemBuilder: (context, index) {
                  final table = index + 1;
                  final taken = _takenTables.contains(table);
                  return _TableCard(
                    table: table,
                    state: taken
                        ? _TableState.taken
                        : selected == table
                            ? _TableState.selected
                            : _TableState.free,
                    onTap: () => _onTableTap(table),
                  );
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24, 8, 24, 18 + bottomInset),
              child: SizedBox(
                width: double.infinity,
                height: 58,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.brandPrimary.withValues(
                          alpha: selected == null ? 0 : 0.24,
                        ),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: FilledButton(
                    onPressed: selected == null ? null : _confirm,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.brandPrimary,
                      disabledBackgroundColor:
                          AppColors.brandPrimary.withValues(alpha: 0.35),
                      foregroundColor: AppColors.white,
                      disabledForegroundColor: AppColors.white,
                      shape: const StadiumBorder(),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: Text(
                        selected == null
                            ? 'Choose a table'
                            : 'Confirm · Table $selected',
                        key: ValueKey(selected),
                        style: GoogleFonts.nunito(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _TableState { free, taken, selected }

class _TableCard extends StatelessWidget {
  const _TableCard({
    required this.table,
    required this.state,
    required this.onTap,
  });

  final int table;
  final _TableState state;
  final VoidCallback onTap;

  static const Color _takenFill = Color(0xFFE3D5BC);
  static const Color _takenInk = Color(0xFF9C8E7C);
  static const Color _halo = Color(0xFFE3D2B6);

  @override
  Widget build(BuildContext context) {
    final taken = state == _TableState.taken;
    final selected = state == _TableState.selected;
    final ink = taken ? _takenInk : AppColors.brandPrimary;
    final statusLabel = switch (state) {
      _TableState.taken => 'Taken',
      _TableState.selected => 'Selected',
      _TableState.free => 'Free',
    };

    return Semantics(
      button: !taken,
      selected: selected,
      enabled: !taken,
      label: 'Table $table, $statusLabel',
      child: AnimatedScale(
        scale: selected ? 1.02 : 1,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: _halo.withValues(alpha: 0.95),
                      spreadRadius: 5,
                    ),
                    BoxShadow(
                      color: AppColors.brandPrimary.withValues(alpha: 0.10),
                      blurRadius: 18,
                      spreadRadius: 6,
                    ),
                  ]
                : taken
                    ? const []
                    : [
                        BoxShadow(
                          color: AppColors.dark.withValues(alpha: 0.05),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
          ),
          child: Material(
            color: taken ? _takenFill : AppColors.white,
            borderRadius: BorderRadius.circular(26),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              splashColor: AppColors.brandPrimary.withValues(alpha: 0.06),
              highlightColor: AppColors.brandPrimary.withValues(alpha: 0.03),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color:
                        selected ? AppColors.brandPrimary : Colors.transparent,
                    width: 2,
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: CustomPaint(
                            painter: _TopDownTablePainter(ink),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Table $table',
                      maxLines: 1,
                      style: GoogleFonts.nunito(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: ink,
                        height: 1.2,
                      ),
                    ),
                    Text(
                      statusLabel,
                      maxLines: 1,
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight:
                            selected ? FontWeight.w800 : FontWeight.w600,
                        color: taken
                            ? _takenInk
                            : selected
                                ? AppColors.brandPrimary
                                : AppColors.textSecondary,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Top-down round table with four rounded chairs (top, bottom, left, right).
class _TopDownTablePainter extends CustomPainter {
  const _TopDownTablePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final c = Offset(size.width / 2, size.height / 2);
    final paint = Paint()..color = color;

    // Round table top.
    canvas.drawCircle(c, s * 0.25, paint);

    // Chairs: rounded rectangles hugging the table.
    final chairLong = s * 0.30;
    final chairShort = s * 0.13;
    final gap = s * 0.31;
    final radius = Radius.circular(chairShort * 0.42);

    void chair(Offset center, bool horizontal) {
      final rect = Rect.fromCenter(
        center: center,
        width: horizontal ? chairLong : chairShort,
        height: horizontal ? chairShort : chairLong,
      );
      canvas.drawRRect(RRect.fromRectAndRadius(rect, radius), paint);
    }

    chair(c.translate(0, -gap), true);
    chair(c.translate(0, gap), true);
    chair(c.translate(-gap, 0), false);
    chair(c.translate(gap, 0), false);
  }

  @override
  bool shouldRepaint(covariant _TopDownTablePainter oldDelegate) =>
      oldDelegate.color != color;
}
