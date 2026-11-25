abstract final class AppAssets {
  static const String logo = 'assets/images/logo.png';
  static const String logoHouse = 'assets/images/logo_house.png';
  static const String dunkinLogo = logo;
  static const String logoBrand = logo;

  // Stay products: 1 = hot cup, 2 = iced cup, 3 = berry pastry
  static const String stayHotCoffee = 'assets/images/stay_hot_coffee.png';
  static const String stayIcedCoffee = 'assets/images/stay_iced_coffee.png';
  static const String stayPastry = 'assets/images/stay_pastry.png';

  static const String heroBrand = stayHotCoffee;

  static const String strawberryFrappe = stayIcedCoffee;
  static const String blueberryBlend = stayIcedCoffee;
  static const String signatureCream = stayHotCoffee;

  static const String cartBag = 'assets/images/bag.png';
  static const String productCupid = stayIcedCoffee;
  static const String productPink = stayHotCoffee;
  static const String productMango = stayIcedCoffee;
  static const String productLemonade = stayHotCoffee;
  static const String productChocolate = stayHotCoffee;
  static const String productStrawberry = stayIcedCoffee;
  static const String productBlueberry = stayIcedCoffee;
  static const String productGlazed = stayPastry;

  static const String icedLatte = stayIcedCoffee;
  static const String icedSpanishLatte = stayIcedCoffee;
  static const String icedColdFoam = stayIcedCoffee;
  static const String icedMatchaLatte = stayIcedCoffee;
  static const String foamIcedLatte = stayIcedCoffee;

  // Pastries / Bakery (mapped to Product 3)
  static const String chocolateChipCookie = stayPastry;
  static const String nutellaCookie = stayPastry;
  static const String pistachioCookie = stayPastry;

  static const String butterCroissant = stayPastry;
  static const String raspberryCroissant = stayPastry;
  static const String chocolateCroissant = stayPastry;

  static const String menuChipCoffee = stayHotCoffee;
  static const String menuChipSignature = stayHotCoffee;
  static const String menuChipBreakfast = stayPastry;
  static const String menuChipIced = stayIcedCoffee;

  static const String categorySignature = logoHouse;
  static const String categoryCookies = stayPastry;
  static const String categoryCroissant = stayPastry;
  static const String categorySnacks = stayPastry;
  static const String categoryCoffee = stayHotCoffee;
  static const String categoryBreakfast = stayPastry;
  static const String categoryIced = stayIcedCoffee;
  static const String categoryFood = stayPastry;
  static const String categoryDesserts = stayPastry;

  static const String iconKcal = 'assets/icons/kcal.png';
  static const String iconCoin = 'assets/icons/coin (1).png';

  static const String exploreSpecialOffers = stayPastry;
  static const String exploreCombos = stayPastry;
  static const String exploreSignature = stayHotCoffee;
  static const String exploreHotDrinks = stayHotCoffee;
  static const String exploreIcedDrinks = stayIcedCoffee;
  static const String exploreFrozenDrinks = stayIcedCoffee;

  static const Map<String, String> categoryIcons = {
    'Coffee': categoryCoffee,
    'Cold': categoryIced,
    'Tea': stayHotCoffee,
    'Pastry': stayPastry,
    'Signature': categorySignature,
    'Stay': categorySignature,
    'Cookies': categoryCookies,
    'Croissant': categoryCroissant,
    'Food': categoryFood,
    'Desserts': categoryDesserts,
    'Snacks': categorySnacks,
    'Breakfast': categoryBreakfast,
    'Iced': categoryIced,
  };
}
