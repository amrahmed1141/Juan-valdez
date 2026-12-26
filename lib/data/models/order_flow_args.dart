import 'cart_item_model.dart';
import 'store_model.dart';

/// How the customer wants to receive the order.
enum OrderFulfillmentType { pickup, dineIn }

/// Arguments for the 5-step JUVA order flow
/// (Order → Café → Time → Payment → QR Code).
class OrderFlowArgs {
  const OrderFlowArgs({
    required this.items,
    this.initialStore,
    this.fulfillmentType = OrderFulfillmentType.pickup,
    this.tableNumber,
  });

  /// Product (and any paired item) chosen on the product screen.
  final List<CartItemModel> items;

  /// Pre-selected café, if any.
  final StoreModel? initialStore;

  /// Dine in (served at the customer's table) or pick up.
  final OrderFulfillmentType fulfillmentType;

  /// Table chosen on the "Pick your table" screen (dine in only).
  final int? tableNumber;

  bool get isDineIn => fulfillmentType == OrderFulfillmentType.dineIn;

  /// e.g. "Dine in · Table 4" or "Pick up".
  String get serviceLabel {
    if (isDineIn) {
      final table = tableNumber;
      return table == null ? 'Dine in' : 'Dine in · Table $table';
    }
    return 'Pick up';
  }

  /// Extra fields appended to the confirmation QR payload.
  String get qrServicePayload {
    if (isDineIn) {
      final table = tableNumber;
      return table == null ? 'mode=dine-in' : 'mode=dine-in | table=$table';
    }
    return 'mode=pickup';
  }

  OrderFlowArgs copyWith({
    List<CartItemModel>? items,
    StoreModel? initialStore,
    OrderFulfillmentType? fulfillmentType,
    int? tableNumber,
  }) {
    return OrderFlowArgs(
      items: items ?? this.items,
      initialStore: initialStore ?? this.initialStore,
      fulfillmentType: fulfillmentType ?? this.fulfillmentType,
      tableNumber: tableNumber ?? this.tableNumber,
    );
  }
}
