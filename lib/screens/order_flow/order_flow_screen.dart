import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../app/routes/app_routes.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/store_geo.dart';
import '../../cubits/cart/cart_cubit.dart';
import '../../cubits/home/home_cubit.dart';
import '../../cubits/home/home_state.dart';
import '../../cubits/order/order_cubit.dart';
import '../../data/mock/product_mock_data.dart';
import '../../data/models/cart_item_model.dart';
import '../../data/models/order_flow_args.dart';
import '../../data/models/order_model.dart';
import '../../data/models/store_model.dart';
import '../../widgets/dunkin_brand.dart';
import 'widgets/cafe_step.dart';
import 'widgets/confirmation_step.dart';
import 'widgets/order_flow_stepper.dart';
import 'widgets/payment_step.dart';
import 'widgets/time_step.dart';

/// 5-step JUVA order flow:
/// 1 Order (product screen) → 2 Café (map) → 3 Time → 4 Payment → 5 QR Code.
class OrderFlowScreen extends StatefulWidget {
  const OrderFlowScreen({super.key, required this.args});

  final OrderFlowArgs args;

  @override
  State<OrderFlowScreen> createState() => _OrderFlowScreenState();
}

class _OrderFlowScreenState extends State<OrderFlowScreen> {
  static const int _firstStep = 2;
  static const int _lastStep = 5;

  int _step = _firstStep;
  bool _forward = true;

  late final List<StoreModel> _stores;
  late StoreModel _store;

  late List<CartItemModel> _items;
  final List<DateTime> _slots = buildPickupSlots();
  TimeSlotKind _timeKind = TimeSlotKind.now;
  int? _slotIndex;
  PaymentMethod _payment = PaymentMethod.applePay;

  bool _processing = false;
  String? _orderId;

  @override
  void initState() {
    super.initState();
    _stores = StoreGeo.rankStores(
      stores: ProductMockData.stores,
      userLat: StoreGeo.mockUserLat,
      userLng: StoreGeo.mockUserLng,
      dineInOnly: false,
    );
    final initial = widget.args.initialStore;
    if (initial != null && initial.isOpen) {
      _store = _stores.firstWhere(
        (s) => s.id == initial.id,
        orElse: () => StoreGeo.nearestOpen(_stores) ?? _stores.first,
      );
    } else {
      _store = StoreGeo.nearestOpen(_stores) ?? _stores.first;
    }

    _items = widget.args.items
        .map((e) => CartItemModel(product: e.product, quantity: e.quantity))
        .toList();
    // Include anything already in the cart (demo cart), without duplicating.
    final cartItems = context.read<CartCubit>().state.items;
    for (final c in cartItems) {
      final exists = _items.any((i) => i.product.id == c.product.id);
      if (!exists) {
        _items.add(CartItemModel(product: c.product, quantity: c.quantity));
      }
    }
  }

  double get _total => _items.fold(0.0, (sum, i) => sum + i.lineTotal);

  String get _formattedTotal => 'EGP ${_total.toStringAsFixed(0)}';

  DateTime? get _scheduledFor =>
      _timeKind == TimeSlotKind.scheduled && _slotIndex != null
          ? _slots[_slotIndex!]
          : null;

  String get _timingLabel {
    final s = _scheduledFor;
    if (s != null) {
      return 'Scheduled · ${formatSlotDay(s)} ${formatSlotTime(s)}';
    }
    return 'Now · Ready in ~${_store.readyInMinutes} min';
  }

  void _goTo(int step) {
    if (step == _step) return;
    if (_orderId != null && step < _lastStep) return;
    setState(() {
      _forward = step > _step;
      _step = step.clamp(_firstStep, _lastStep);
    });
  }

  void _back() {
    if (_processing) return;
    if (_step == _lastStep && _orderId != null) {
      _done();
      return;
    }
    if (_step > _firstStep) {
      HapticFeedback.selectionClick();
      _goTo(_step - 1);
    } else {
      Navigator.of(context).pop();
    }
  }

  void _onStepperTap(int step) {
    if (_processing) return;
    if (step <= 1) {
      Navigator.of(context).pop();
      return;
    }
    if (step < _step) _goTo(step);
  }

  void _confirmCafe() {
    if (!_store.isOpen) return;
    HapticFeedback.lightImpact();
    context.read<HomeCubit>().setFulfillment(
          mode: FulfillmentMode.pickup,
          store: _store,
        );
    _goTo(3);
  }

  Future<void> _pay() async {
    if (_processing || _items.isEmpty) return;
    setState(() => _processing = true);
    HapticFeedback.mediumImpact();
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;

    final order = context.read<OrderCubit>().placeBuyNowOrder(
          items: List.unmodifiable(_items),
          mode: widget.args.isDineIn
              ? FulfillmentMode.dineIn
              : FulfillmentMode.pickup,
          store: _store,
          payment: _payment,
          timeKind: _timeKind,
          scheduledFor: _scheduledFor,
        );
    final points = (_total / 1.25).round().clamp(5, 120);
    context.read<HomeCubit>().earnPoints(points);

    setState(() {
      _processing = false;
      _orderId = order.id;
      _forward = true;
      _step = _lastStep;
    });
  }

  void _done() {
    HapticFeedback.lightImpact();
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.home,
      (route) => false,
    );
  }

  String get _headerTitle => switch (_step) {
        2 => 'Choose your café',
        3 => 'Pickup time',
        4 => 'Payment',
        _ => 'Order confirmed',
      };

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final order = _orderId == null
        ? null
        : context.watch<OrderCubit>().state.byId(_orderId!);

    return PopScope(
      canPop: _step == _firstStep,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _back();
      },
      child: Scaffold(
        backgroundColor: AppColors.cream,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    DunkinIconButton(
                      icon: _step == _lastStep && _orderId != null
                          ? Icons.close_rounded
                          : Icons.arrow_back_rounded,
                      onTap: _back,
                      size: 40,
                      iconSize: 20,
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 260),
                            child: Text(
                              _step == _lastStep && order != null
                                  ? 'Order #${order.shortId}'
                                  : _headerTitle,
                              key: ValueKey('title-$_step-${order?.shortId}'),
                              style: GoogleFonts.nunito(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            'Step $_step of 5',
                            style: GoogleFonts.nunito(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 14, 8, 10),
                child: OrderFlowStepper(
                  currentStep: _step,
                  onStepTap: _onStepperTap,
                  allowBackNavigation: _orderId == null && !_processing,
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 380),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  layoutBuilder: (currentChild, previousChildren) {
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        ...previousChildren,
                        if (currentChild != null) currentChild,
                      ],
                    );
                  },
                  transitionBuilder: (child, animation) {
                    final incoming = child.key == ValueKey(_step);
                    final dx = _forward ? 0.08 : -0.08;
                    final begin = incoming ? Offset(dx, 0) : Offset(-dx, 0);
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: begin,
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey(_step),
                    child: _buildStep(order),
                  ),
                ),
              ),
              _BottomCta(
                step: _step,
                bottomInset: bottomInset,
                processing: _processing,
                store: _store,
                total: _formattedTotal,
                payAtCafe: _payment == PaymentMethod.cash,
                onConfirmCafe: _confirmCafe,
                onContinue: () {
                  HapticFeedback.selectionClick();
                  _goTo(4);
                },
                onPay: _pay,
                onDone: _done,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(OrderModel? order) {
    switch (_step) {
      case 2:
        return CafeStep(
          stores: _stores,
          selected: _store,
          userLat: StoreGeo.mockUserLat,
          userLng: StoreGeo.mockUserLng,
          onSelect: (s) => setState(() => _store = s),
        );
      case 3:
        return TimeStep(
          store: _store,
          timeKind: _timeKind,
          slots: _slots,
          selectedSlotIndex: _slotIndex,
          onSelectNow: () => setState(() {
            _timeKind = TimeSlotKind.now;
            _slotIndex = null;
          }),
          onSelectSchedule: () => setState(() {
            _timeKind = TimeSlotKind.scheduled;
            _slotIndex ??= 0;
          }),
          onSelectSlot: (i) => setState(() {
            _timeKind = TimeSlotKind.scheduled;
            _slotIndex = i;
          }),
        );
      case 4:
        return PaymentStep(
          items: _items,
          store: _store,
          serviceLabel: widget.args.serviceLabel,
          isDineIn: widget.args.isDineIn,
          timingLabel: _timingLabel,
          payment: _payment,
          onPaymentChanged: (m) => setState(() => _payment = m),
          onEditCafe: () => _goTo(2),
          onEditTime: () => _goTo(3),
        );
      default:
        if (order == null) return const SizedBox.shrink();
        return ConfirmationStep(order: order, fulfillment: widget.args);
    }
  }
}

class _BottomCta extends StatelessWidget {
  const _BottomCta({
    required this.step,
    required this.bottomInset,
    required this.processing,
    required this.store,
    required this.total,
    required this.payAtCafe,
    required this.onConfirmCafe,
    required this.onContinue,
    required this.onPay,
    required this.onDone,
  });

  final int step;
  final double bottomInset;
  final bool processing;
  final StoreModel store;
  final String total;
  final bool payAtCafe;
  final VoidCallback onConfirmCafe;
  final VoidCallback onContinue;
  final VoidCallback onPay;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final closed = !store.isOpen;
    String label;
    VoidCallback? onTap;
    switch (step) {
      case 2:
        label = closed
            ? AppStrings.storeClosedHint
            : '${AppStrings.confirm} · ${store.name}';
        onTap = closed ? null : onConfirmCafe;
      case 3:
        label = 'Continue to Payment';
        onTap = onContinue;
      case 4:
        label = payAtCafe ? 'Place Order · $total' : 'Pay · $total';
        onTap = processing ? null : onPay;
      default:
        label = 'Done';
        onTap = onDone;
    }

    return Container(
      padding: EdgeInsets.fromLTRB(20, 10, 20, 12 + bottomInset),
      decoration: BoxDecoration(
        color: AppColors.cream,
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: onTap == null
                ? const []
                : [
                    BoxShadow(
                      color: AppColors.brandRed.withValues(alpha: 0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: FilledButton(
            onPressed: onTap,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.brandRed,
              disabledBackgroundColor: processing
                  ? AppColors.brandRed
                  : AppColors.brandRed.withValues(alpha: 0.35),
              foregroundColor: Colors.white,
              disabledForegroundColor: Colors.white,
              shape: const StadiumBorder(),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              child: processing && step == 4
                  ? Row(
                      key: const ValueKey('processing'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Processing…',
                          style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      label,
                      key: ValueKey(label),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.nunito(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
