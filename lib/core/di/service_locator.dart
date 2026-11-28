import 'package:get_it/get_it.dart';
import 'package:greener/feature/favorite/repository/favorite_repository.dart';
import 'package:greener/feature/favorite/repository/i_favorite_repository.dart';
import 'package:greener/feature/my_garden/repository/i_my_garden_repository.dart';
import 'package:greener/feature/my_garden/repository/my_garden_repository.dart';
import 'package:greener/feature/plant_details/repository/i_plant_details_repository.dart';
import 'package:greener/feature/plant_details/repository/plant_details_repository.dart';
import 'package:greener/feature/search/repository/i_search_repository.dart';
import 'package:greener/feature/search/repository/search_repository.dart';
import 'package:greener/feature/vertical_plant_card_list/repository/i_vertical_plant_card_list_repository.dart';
import 'package:greener/feature/vertical_plant_card_list/repository/vertical_plant_card_list_repository.dart';

import '../../feature/authentication/repository/authentication_repository.dart';
import '../../feature/authentication/repository/authentication_repository_implementation.dart';
import '../interface/i_api_service.dart';
import '../interface/i_storage_service.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

final GetIt sl = GetIt.instance;

Future<void> setupServiceLocator() async {
  sl.registerLazySingleton<IApiService>(() => ApiService.instance);
  sl.registerLazySingleton<IStorageService>(() => StorageService.instance);

  sl.registerLazySingleton<IAuthenticationRepository>(
    () => AuthenticationRepository(sl<IStorageService>()),
  );
  sl.registerLazySingleton<IFavoriteRepository>(
    () => FavoriteRepository(sl<IStorageService>()),
  );
  sl.registerLazySingleton<IMyGardenRepository>(
    () => MyGardenRepository(sl<IStorageService>()),
  );
  sl.registerLazySingleton<IPlantDetailsRepository>(
    () => PlantDetailsRepository(sl<IApiService>()),
  );
  sl.registerLazySingleton<ISearchRepository>(
    () => SearchRepository(sl<IApiService>()),
  );
  sl.registerLazySingleton<IVerticalPlantCardListRepository>(
    () => VerticalPlantCardListRepository(sl<IApiService>()),
  );
}
