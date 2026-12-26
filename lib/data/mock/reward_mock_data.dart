import '../../core/constants/app_assets.dart';
import '../models/reward_model.dart';

abstract final class RewardMockData {
  static const List<RewardModel> all = [
    RewardModel(
      id: 'rw_espresso',
      title: 'Free Espresso',
      imagePath: AppAssets.stayHotCoffee,
      costPts: 400,
    ),
    RewardModel(
      id: 'rw_americano',
      title: 'Free Americano',
      imagePath: AppAssets.stayHotCoffee,
      costPts: 500,
    ),
    RewardModel(
      id: 'rw_pastry',
      title: 'Free Berry Custard Danish',
      imagePath: AppAssets.stayPastry,
      costPts: 600,
    ),
    RewardModel(
      id: 'rw_latte',
      title: 'Free Latte',
      imagePath: AppAssets.stayHotCoffee,
      costPts: 700,
    ),
    RewardModel(
      id: 'rw_iced_latte',
      title: 'Free Iced Latte',
      imagePath: AppAssets.stayIcedCoffee,
      costPts: 800,
    ),
    RewardModel(
      id: 'rw_clouded',
      title: 'Free Clouded Americano',
      imagePath: AppAssets.stayIcedCoffee,
      costPts: 900,
    ),
    RewardModel(
      id: 'rw_spanish',
      title: 'Free Iced Spanish Latte',
      imagePath: AppAssets.stayIcedCoffee,
      costPts: 1000,
    ),
    RewardModel(
      id: 'rw_berry_crown',
      title: 'Free JUVA Berry Crown',
      imagePath: AppAssets.stayPastry,
      costPts: 1100,
    ),
    RewardModel(
      id: 'rw_matcha',
      title: 'Free Strawberry Cream Matcha',
      imagePath: AppAssets.stayIcedCoffee,
      costPts: 1200,
    ),
    RewardModel(
      id: 'rw_combo',
      title: 'Free Coffee + Pastry Combo',
      imagePath: AppAssets.stayPastry,
      costPts: 1500,
    ),
  ];
}
