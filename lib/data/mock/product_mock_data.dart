import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import '../models/store_model.dart';

abstract final class ProductMockData {
  static const List<String> categories = [
    AppStrings.categoryCoffee,
    AppStrings.categoryIced,
    AppStrings.categoryCroissant,
    AppStrings.categoryFood,
    AppStrings.categorySignature,
    AppStrings.categoryDesserts,
  ];

  static const List<({String imagePath, String label})> exploreCategories = [
    (
      imagePath: AppAssets.stayHotCoffee,
      label: AppStrings.exploreHotDrinks,
    ),
    (
      imagePath: AppAssets.stayIcedCoffee,
      label: AppStrings.exploreIcedDrinks,
    ),
    (
      imagePath: AppAssets.stayIcedCoffee,
      label: AppStrings.exploreFrozenDrinks,
    ),
    (
      imagePath: AppAssets.stayHotCoffee,
      label: AppStrings.exploreSignature,
    ),
    (
      imagePath: AppAssets.stayPastry,
      label: AppStrings.exploreCroissant,
    ),
    (
      imagePath: AppAssets.stayHotCoffee,
      label: AppStrings.exploreCombos,
    ),
    (
      imagePath: AppAssets.stayPastry,
      label: AppStrings.exploreSpecialOffers,
    ),
  ];

  static const List<({String emoji, String label})> menuCategories = [
    (emoji: '☕', label: 'COFFEE'),
    (emoji: '🧊', label: 'COLD'),
    (emoji: '🥐', label: 'PASTRY'),
    (emoji: '🍵', label: 'TEA'),
  ];

  // ── Hot Coffee & White Shots (Product 1: stayHotCoffee) ──────────────────

  static const ProductModel espresso = ProductModel(
    id: 'espresso',
    name: 'Espresso',
    description: 'A rich, concentrated coffee shot with a bold finish.',
    price: 90,
    imagePath: AppAssets.stayHotCoffee,
    pastelColor: AppColors.pastelPeach,
    category: AppStrings.categoryCoffee,
    highlight: 'Hot · Shot · Bold',
  );

  static const ProductModel americano = ProductModel(
    id: 'americano',
    name: 'Americano',
    description: 'Smooth espresso balanced with hot water for a lighter cup.',
    price: 110,
    imagePath: AppAssets.stayHotCoffee,
    pastelColor: AppColors.pastelCream,
    category: AppStrings.categoryCoffee,
    highlight: 'Hot · Smooth · Classic',
  );

  static const ProductModel v60FilterCoffee = ProductModel(
    id: 'v60_filter',
    name: 'V60 (Filter Coffee)',
    description: 'A carefully brewed coffee with a clean, delicate flavor.',
    price: 220,
    imagePath: AppAssets.stayHotCoffee,
    pastelColor: AppColors.pastelYellow,
    category: AppStrings.categoryCoffee,
    highlight: 'Hot · Filter · Clean',
  );

  static const ProductModel warmCloudedAmericano = ProductModel(
    id: 'warm_clouded_americano',
    name: 'Warm Clouded Americano',
    description: 'A bold Americano with a soft, creamy finish.',
    price: 160,
    imagePath: AppAssets.stayHotCoffee,
    pastelColor: AppColors.pastelPeach,
    category: AppStrings.categoryCoffee,
    highlight: 'Signature · Warm · Creamy',
  );

  static const ProductModel macchiato = ProductModel(
    id: 'macchiato',
    name: 'Macchiato',
    description: 'A bold espresso softened with a delicate touch of milk.',
    price: 115,
    imagePath: AppAssets.stayHotCoffee,
    pastelColor: AppColors.pastelCream,
    category: AppStrings.categoryCoffee,
    highlight: 'White Shot · Bold · Milk',
  );

  static const ProductModel cortado = ProductModel(
    id: 'cortado',
    name: 'Cortado',
    description: 'Equal parts espresso and milk, balanced in every sip.',
    price: 140,
    imagePath: AppAssets.stayHotCoffee,
    pastelColor: AppColors.pastelMint,
    category: AppStrings.categoryCoffee,
    highlight: 'White Shot · Balanced · Short',
  );

  static const ProductModel flatWhite = ProductModel(
    id: 'flat_white',
    name: 'Flat White',
    description:
        'Rich espresso blended with velvety milk for a smooth, silky cup.',
    price: 140,
    imagePath: AppAssets.stayHotCoffee,
    pastelColor: AppColors.pastelCream,
    category: AppStrings.categoryCoffee,
    highlight: 'White Shot · Velvety · Smooth',
  );

  static const ProductModel latte = ProductModel(
    id: 'latte',
    name: 'Latte',
    description:
        'Smooth espresso meets creamy milk in this everyday favorite.',
    price: 150,
    imagePath: AppAssets.stayHotCoffee,
    pastelColor: AppColors.pastelYellow,
    category: AppStrings.categoryCoffee,
    highlight: 'White Shot · Creamy · Classic',
  );

  static const ProductModel spanishLatte = ProductModel(
    id: 'spanish_latte',
    name: 'Spanish Latte',
    description: 'A creamy espresso favorite with a touch of sweet richness.',
    price: 170,
    imagePath: AppAssets.stayHotCoffee,
    pastelColor: AppColors.pastelPeach,
    category: AppStrings.categoryCoffee,
    highlight: 'White Shot · Sweet · Creamy',
  );

  static const ProductModel mocha = ProductModel(
    id: 'mocha',
    name: 'Mocha',
    description: 'A comforting blend of espresso, chocolate, and steamed milk.',
    price: 190,
    imagePath: AppAssets.stayHotCoffee,
    pastelColor: AppColors.pastelPink,
    category: AppStrings.categoryCoffee,
    highlight: 'White Shot · Chocolate · Cozy',
  );

  static const ProductModel hotMatcha = ProductModel(
    id: 'hot_matcha',
    name: 'Hot Matcha',
    description: 'Earthy matcha whisked into a warm, smooth, comforting cup.',
    price: 180,
    imagePath: AppAssets.stayHotCoffee,
    pastelColor: AppColors.pastelMint,
    category: AppStrings.categoryCoffee,
    highlight: 'Hot · Matcha · Earthy',
  );

  static const ProductModel chaiLatte = ProductModel(
    id: 'chai_latte',
    name: 'Chai Latte',
    description: 'A warming blend of aromatic spices and creamy milk.',
    price: 220,
    imagePath: AppAssets.stayHotCoffee,
    pastelColor: AppColors.pastelPeach,
    category: AppStrings.categoryCoffee,
    highlight: 'Signature · Spiced · Creamy',
  );

  // ── Cold / Iced Drinks (Product 2: stayIcedCoffee) ──────────────────────

  static const ProductModel icedAmericano = ProductModel(
    id: 'iced_americano',
    name: 'Iced Americano',
    description: 'Bold espresso served over ice for a crisp, refreshing sip.',
    price: 120,
    imagePath: AppAssets.stayIcedCoffee,
    pastelColor: AppColors.pastelBlue,
    category: AppStrings.categoryIced,
    highlight: 'Iced · Crisp · Bold',
  );

  static const ProductModel icedFilter = ProductModel(
    id: 'iced_filter',
    name: 'Iced Filter',
    description: 'A refreshing cold coffee with a clean, delicate taste.',
    price: 220,
    imagePath: AppAssets.stayIcedCoffee,
    pastelColor: AppColors.pastelCream,
    category: AppStrings.categoryIced,
    highlight: 'Iced · Filter · Clean',
  );

  static const ProductModel bananaLatte = ProductModel(
    id: 'banana_latte',
    name: 'Banana Latte',
    description: 'A creamy latte with a naturally sweet banana twist.',
    price: 230,
    imagePath: AppAssets.stayIcedCoffee,
    pastelColor: AppColors.pastelYellow,
    category: AppStrings.categoryIced,
    highlight: 'Signature · Sweet · Creamy',
  );

  static const ProductModel cloudedAmericano = ProductModel(
    id: 'clouded_americano',
    name: 'Clouded Americano',
    description: 'A bold iced Americano with a soft, creamy finish.',
    price: 170,
    imagePath: AppAssets.stayIcedCoffee,
    pastelColor: AppColors.pastelPeach,
    category: AppStrings.categoryIced,
    highlight: 'Signature · Iced · Creamy',
  );

  static const ProductModel icedLatteProduct = ProductModel(
    id: 'iced_latte',
    name: 'Iced Latte',
    description:
        'Smooth espresso and chilled milk come together over ice. Regular 140 LE · Large 160 LE.',
    price: 140,
    imagePath: AppAssets.stayIcedCoffee,
    pastelColor: AppColors.pastelBlue,
    category: AppStrings.categoryIced,
    highlight: 'Cubes & Blended · Smooth · Iced',
  );

  static const ProductModel icedSpanishLatteProduct = ProductModel(
    id: 'iced_spanish_latte',
    name: 'Iced Spanish Latte',
    description:
        'A chilled, creamy espresso with a touch of sweetness. Regular 145 LE · Large 165 LE.',
    price: 145,
    imagePath: AppAssets.stayIcedCoffee,
    pastelColor: AppColors.pastelCream,
    category: AppStrings.categoryIced,
    highlight: 'Cubes & Blended · Sweet · Creamy',
  );

  static const ProductModel icedMocha = ProductModel(
    id: 'iced_mocha',
    name: 'Iced Mocha',
    description: 'Rich chocolate and espresso blended with chilled, creamy milk.',
    price: 200,
    imagePath: AppAssets.stayIcedCoffee,
    pastelColor: AppColors.pastelPink,
    category: AppStrings.categoryIced,
    highlight: 'Iced · Chocolate · Creamy',
  );

  static const ProductModel icedMatcha = ProductModel(
    id: 'iced_matcha',
    name: 'Iced Matcha',
    description:
        'Fresh, earthy matcha served chilled for a refreshing moment. Regular 150 LE · Large 170 LE.',
    price: 150,
    imagePath: AppAssets.stayIcedCoffee,
    pastelColor: AppColors.pastelMint,
    category: AppStrings.categoryIced,
    highlight: 'Cubes & Blended · Matcha · Fresh',
  );

  static const ProductModel strawberryMatcha = ProductModel(
    id: 'strawberry_matcha',
    name: 'Strawberry Matcha',
    description:
        'Earthy matcha meets sweet strawberry in a colorful, creamy blend. Regular 170 LE · Large 190 LE.',
    price: 170,
    imagePath: AppAssets.stayIcedCoffee,
    pastelColor: AppColors.pastelPink,
    category: AppStrings.categoryIced,
    highlight: 'Cubes & Blended · Strawberry · Matcha',
  );

  static const ProductModel strawberryCreamMatcha = ProductModel(
    id: 'strawberry_cream_matcha',
    name: 'Strawberry Cream Matcha',
    description:
        'Smooth, earthy matcha layered with sweet strawberry and a creamy finish.',
    price: 270,
    imagePath: AppAssets.stayIcedCoffee,
    pastelColor: AppColors.pastelPink,
    category: AppStrings.categoryIced,
    highlight: 'Signature · Strawberry · Creamy',
  );

  static const ProductModel raspberryIcedTea = ProductModel(
    id: 'raspberry_iced_tea',
    name: 'Raspberry Iced Tea',
    description:
        'Refreshing iced tea with vibrant raspberry notes. Regular 130 LE · Large 155 LE.',
    price: 130,
    imagePath: AppAssets.stayIcedCoffee,
    pastelColor: AppColors.pastelPink,
    category: AppStrings.categoryIced,
    highlight: 'Cubes & Blended · Berry · Iced',
  );

  static const ProductModel peachIcedTea = ProductModel(
    id: 'peach_iced_tea',
    name: 'Peach Iced Tea',
    description:
        'Refreshing iced tea with a delicate, fruity peach flavor. Regular 130 LE · Large 155 LE.',
    price: 130,
    imagePath: AppAssets.stayIcedCoffee,
    pastelColor: AppColors.pastelPeach,
    category: AppStrings.categoryIced,
    highlight: 'Iced Tea · Peach · Fruity',
  );

  // ── Tea & Infusions (Product 1: stayHotCoffee) ──────────────────────────

  static const ProductModel englishBreakfastTea = ProductModel(
    id: 'english_breakfast_tea',
    name: 'English Breakfast Tea',
    description: 'A full-bodied black tea made for a comforting cup.',
    price: 90,
    imagePath: AppAssets.stayHotCoffee,
    pastelColor: AppColors.pastelCream,
    category: AppStrings.categoryFood,
    highlight: 'Tea · Classic · Comforting',
  );

  static const ProductModel earlGreyTea = ProductModel(
    id: 'earl_grey_tea',
    name: 'Earl Grey Tea',
    description: 'A fragrant black tea with delicate notes of bergamot.',
    price: 90,
    imagePath: AppAssets.stayHotCoffee,
    pastelColor: AppColors.pastelLavender,
    category: AppStrings.categoryFood,
    highlight: 'Tea · Bergamot · Fragrant',
  );

  static const ProductModel lemonGingerInfusion = ProductModel(
    id: 'lemon_ginger_infusion',
    name: 'Lemon & Ginger Infusion',
    description: 'A bright, warming infusion with zesty lemon and ginger.',
    price: 100,
    imagePath: AppAssets.stayHotCoffee,
    pastelColor: AppColors.pastelYellow,
    category: AppStrings.categoryFood,
    highlight: 'Infusion · Zesty · Warming',
  );

  static const ProductModel greenTea = ProductModel(
    id: 'green_tea',
    name: 'Green Tea',
    description: 'A light, delicate brew with a clean, refreshing finish.',
    price: 90,
    imagePath: AppAssets.stayHotCoffee,
    pastelColor: AppColors.pastelMint,
    category: AppStrings.categoryFood,
    highlight: 'Tea · Light · Refreshing',
  );

  static const ProductModel blueberryRaspberryInfusion = ProductModel(
    id: 'blueberry_raspberry_infusion',
    name: 'Blueberry & Raspberry Infusion',
    description:
        'A fruity infusion bringing together sweet blackberry and raspberry notes.',
    price: 100,
    imagePath: AppAssets.stayHotCoffee,
    pastelColor: AppColors.pastelPink,
    category: AppStrings.categoryFood,
    highlight: 'Infusion · Berry · Fruity',
  );

  static const ProductModel organicChamomile = ProductModel(
    id: 'organic_chamomile',
    name: 'Organic Chamomile',
    description: 'A gentle floral infusion for a quiet, calming moment.',
    price: 90,
    imagePath: AppAssets.stayHotCoffee,
    pastelColor: AppColors.pastelCream,
    category: AppStrings.categoryFood,
    highlight: 'Infusion · Floral · Calming',
  );

  // ── Pastry & Bakery (Product 3: stayPastry) ─────────────────────────────

  static const ProductModel berryDanish = ProductModel(
    id: 'berry_danish',
    name: 'Berry Custard Danish',
    description:
        'Flaky laminated pastry filled with silky vanilla cream and topped with fresh blueberries and raspberries.',
    price: 145,
    imagePath: AppAssets.stayPastry,
    pastelColor: AppColors.pastelPeach,
    category: AppStrings.categoryCroissant,
    highlight: 'Flaky · Vanilla Cream · Fresh Berries',
  );

  static const ProductModel butterCroissant = ProductModel(
    id: 'butter_croissant',
    name: 'Flaky Butter Pastry',
    description: 'Golden layered pastry baked fresh every morning.',
    price: 110,
    imagePath: AppAssets.stayPastry,
    pastelColor: AppColors.pastelCream,
    category: AppStrings.categoryCroissant,
    highlight: 'Buttery · Flaky · Classic',
  );

  static const ProductModel raspberryDanish = ProductModel(
    id: 'raspberry_danish',
    name: 'Raspberry Cream Roll',
    description: 'Caramelized swirl pastry topped with fresh raspberries.',
    price: 155,
    imagePath: AppAssets.stayPastry,
    pastelColor: AppColors.pastelPink,
    category: AppStrings.categoryCroissant,
    highlight: 'Raspberry · Cream · Fresh',
  );

  static const ProductModel blueberryPastry = ProductModel(
    id: 'blueberry_pastry',
    name: 'Blueberry Custard Brioche',
    description: 'Soft golden pastry crowned with sweet custard and blueberries.',
    price: 150,
    imagePath: AppAssets.stayPastry,
    pastelColor: AppColors.pastelLavender,
    category: AppStrings.categoryCroissant,
    highlight: 'Blueberry · Custard · Soft',
  );

  static const ProductModel signatureBerryTart = ProductModel(
    id: 'signature_berry_tart',
    name: 'Stay Berry Crown',
    description:
        'Our signature laminated crown pastry layered with crème pâtissière and mixed berries.',
    price: 165,
    imagePath: AppAssets.stayPastry,
    pastelColor: AppColors.pastelYellow,
    category: AppStrings.categoryDesserts,
    highlight: 'Signature · Pastry · Mixed Berries',
  );

  static const ProductModel vanillaCreamSwirl = ProductModel(
    id: 'vanilla_cream_swirl',
    name: 'Vanilla Cream Swirl',
    description: 'Crisp caramelized layers with a rich vanilla bean center.',
    price: 135,
    imagePath: AppAssets.stayPastry,
    pastelColor: AppColors.pastelCream,
    category: AppStrings.categoryDesserts,
    highlight: 'Bakery · Vanilla · Crisp',
  );

  /// Compatibility aliases used across widgets.
  static const ProductModel stayCoffee = latte;
  static const ProductModel signatureCream = strawberryCreamMatcha;
  static const ProductModel strawberryFrappe = strawberryMatcha;
  static const ProductModel blueberryBlend = raspberryIcedTea;
  static const ProductModel icedSpanishLatte = icedSpanishLatteProduct;
  static const ProductModel icedLatte = icedLatteProduct;
  static const ProductModel icedColdFoam = cloudedAmericano;
  static const ProductModel icedMatchaLatte = icedMatcha;
  static const ProductModel coldBrew = icedAmericano;
  static const ProductModel chocolateChipCookie = berryDanish;
  static const ProductModel nutellaCookie = signatureBerryTart;
  static const ProductModel pistachioCookie = vanillaCreamSwirl;
  static const ProductModel chocolateCroissant = raspberryDanish;
  static const ProductModel raspberryCroissant = berryDanish;

  static const List<ProductModel> stayFeatured = [
    latte,
    icedSpanishLatteProduct,
    berryDanish,
    strawberryCreamMatcha,
  ];

  static List<ProductModel> get allProducts => [
        // Coffee
        espresso,
        americano,
        v60FilterCoffee,
        warmCloudedAmericano,
        macchiato,
        cortado,
        flatWhite,
        latte,
        spanishLatte,
        mocha,
        hotMatcha,
        chaiLatte,
        // Cold
        icedAmericano,
        icedFilter,
        bananaLatte,
        cloudedAmericano,
        icedLatteProduct,
        icedSpanishLatteProduct,
        icedMocha,
        icedMatcha,
        strawberryMatcha,
        strawberryCreamMatcha,
        raspberryIcedTea,
        peachIcedTea,
        // Tea
        englishBreakfastTea,
        earlGreyTea,
        lemonGingerInfusion,
        greenTea,
        blueberryRaspberryInfusion,
        organicChamomile,
        // Pastry & Bakery
        berryDanish,
        butterCroissant,
        raspberryDanish,
        blueberryPastry,
        signatureBerryTart,
        vanillaCreamSwirl,
      ];

  static List<ProductModel> get signatureProducts => [
        chaiLatte,
        warmCloudedAmericano,
        bananaLatte,
        cloudedAmericano,
        strawberryCreamMatcha,
        berryDanish,
      ];

  static List<ProductModel> get trending => [
        berryDanish,
        strawberryCreamMatcha,
        spanishLatte,
        bananaLatte,
        cloudedAmericano,
        chaiLatte,
      ];

  static ProductModel get pickedForYou => strawberryCreamMatcha;

  static ProductModel get signaturePastry => berryDanish;

  static List<CartItemModel> get usualOrder => [
        const CartItemModel(product: latte, quantity: 1),
        const CartItemModel(product: berryDanish, quantity: 1),
      ];

  static double get usualOrderTotal =>
      usualOrder.fold(0.0, (sum, item) => sum + item.lineTotal);

  static List<ProductModel> byCategory(String category) {
    switch (category) {
      case AppStrings.categoryCoffee:
      case AppStrings.exploreHotDrinks:
        return allProducts
            .where((p) => p.category == AppStrings.categoryCoffee)
            .toList(growable: false);
      case AppStrings.categoryIced:
      case AppStrings.exploreIcedDrinks:
      case AppStrings.exploreFrozenDrinks:
        return allProducts
            .where((p) => p.category == AppStrings.categoryIced)
            .toList(growable: false);
      case AppStrings.categoryCroissant:
      case AppStrings.exploreCroissant:
        return allProducts
            .where((p) => p.category == AppStrings.categoryCroissant)
            .toList(growable: false);
      case AppStrings.categoryFood:
      case AppStrings.exploreCombos:
        return allProducts
            .where((p) => p.category == AppStrings.categoryFood)
            .toList(growable: false);
      case AppStrings.categorySignature:
      case AppStrings.exploreSignature:
      case AppStrings.exploreSpecialOffers:
        return signatureProducts;
      case AppStrings.categoryDesserts:
      case AppStrings.exploreCookies:
        return allProducts
            .where((p) =>
                p.category == AppStrings.categoryDesserts ||
                p.category == AppStrings.categoryCroissant)
            .toList(growable: false);
      default:
        return allProducts;
    }
  }

  static ProductModel byId(String id) {
    return allProducts.firstWhere(
      (d) => d.id == id,
      orElse: () => latte,
    );
  }

  static List<ProductModel> pairsWellWith(ProductModel product) {
    final isDrink = product.category == AppStrings.categoryCoffee ||
        product.category == AppStrings.categoryIced ||
        product.category == AppStrings.categoryFood;
    final isPastry = product.category == AppStrings.categoryCroissant ||
        product.category == AppStrings.categoryDesserts;

    if (isDrink) {
      const pastryIds = [
        'berry_danish',
        'butter_croissant',
        'signature_berry_tart',
        'raspberry_danish',
      ];
      return pastryIds
          .map(byId)
          .where((d) => d.id != product.id)
          .take(3)
          .toList(growable: false);
    }

    if (isPastry) {
      const coffeeIds = [
        'latte',
        'iced_spanish_latte',
        'clouded_americano',
        'flat_white',
      ];
      return coffeeIds
          .map(byId)
          .where((d) => d.id != product.id)
          .take(3)
          .toList(growable: false);
    }

    return allProducts
        .where((d) => d.id != product.id && d.category != product.category)
        .take(3)
        .toList(growable: false);
  }

  static StoreModel storeById(String id) {
    return stores.firstWhere(
      (s) => s.id == id,
      orElse: () => defaultStore,
    );
  }

  static const StoreModel defaultStore = StoreModel(
    id: 'zamalek',
    name: 'Stay Zamalek',
    distanceKm: 0.6,
    status: 'Open',
    readyInMinutes: 6,
    latitude: 30.0626,
    longitude: 31.2197,
    isOpen: true,
    hours: '07:00 AM – 12:00 AM',
    supportsDineIn: true,
    address: 'Zamalek, Cairo',
  );

  static const List<StoreModel> stores = [
    defaultStore,
    StoreModel(
      id: 'new_cairo',
      name: 'Stay New Cairo',
      distanceKm: 2.4,
      status: 'Open',
      readyInMinutes: 8,
      latitude: 30.0074,
      longitude: 31.4913,
      isOpen: true,
      hours: '07:00 AM – 12:00 AM',
      supportsDineIn: true,
      address: 'New Cairo',
    ),
    StoreModel(
      id: 'maadi',
      name: 'Stay Maadi',
      distanceKm: 3.1,
      status: 'Open',
      readyInMinutes: 10,
      latitude: 29.9602,
      longitude: 31.2569,
      isOpen: true,
      hours: '07:00 AM – 11:00 PM',
      supportsDineIn: true,
      address: 'Maadi, Cairo',
    ),
    StoreModel(
      id: 'alex',
      name: 'Stay Alexandria',
      distanceKm: 180,
      status: 'Closed',
      readyInMinutes: 15,
      latitude: 31.2001,
      longitude: 29.9187,
      isOpen: false,
      hours: '08:00 AM – 11:00 PM',
      supportsDineIn: true,
      address: 'Alexandria',
    ),
  ];
}
