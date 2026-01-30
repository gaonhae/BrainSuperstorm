import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:brain_superstorm/app.dart';
import 'package:brain_superstorm/core/config/env_config.dart';
import 'package:brain_superstorm/core/services/device_id_service.dart';
import 'package:brain_superstorm/core/services/local_storage_service.dart';
import 'package:brain_superstorm/core/services/network_service.dart';
import 'package:brain_superstorm/core/services/offline_queue_service.dart';
import 'package:brain_superstorm/data/repositories/idea_repository.dart';
import 'package:brain_superstorm/data/repositories/link_repository.dart';
import 'package:brain_superstorm/data/repositories/supabase_idea_repository.dart';
import 'package:brain_superstorm/data/repositories/supabase_link_repository.dart';
import 'package:brain_superstorm/features/home/view_models/home_view_model.dart';
import 'package:brain_superstorm/features/archive/view_models/archive_view_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );

  // Initialize local storage
  final LocalStorageService localStorageService = LocalStorageService();
  await localStorageService.init();

  // Initialize services
  final DeviceIdService deviceIdService = DeviceIdService(localStorageService);
  final NetworkService networkService = NetworkService();
  await networkService.init();
  final OfflineQueueService offlineQueueService =
      OfflineQueueService(localStorageService);

  // Initialize repositories
  final SupabaseClient supabaseClient = Supabase.instance.client;
  final IdeaRepository ideaRepository = SupabaseIdeaRepository(supabaseClient);
  final LinkRepository linkRepository = SupabaseLinkRepository(supabaseClient);

  runApp(
    MultiProvider(
      providers: [
        Provider<DeviceIdService>.value(value: deviceIdService),
        Provider<NetworkService>.value(value: networkService),
        Provider<OfflineQueueService>.value(value: offlineQueueService),
        Provider<IdeaRepository>.value(value: ideaRepository),
        Provider<LinkRepository>.value(value: linkRepository),
        ChangeNotifierProvider<HomeViewModel>(
          create: (BuildContext context) => HomeViewModel(
            ideaRepository: ideaRepository,
            linkRepository: linkRepository,
            deviceIdService: deviceIdService,
            networkService: networkService,
            offlineQueueService: offlineQueueService,
          ),
        ),
        ChangeNotifierProvider<ArchiveViewModel>(
          create: (BuildContext context) => ArchiveViewModel(
            ideaRepository: ideaRepository,
            deviceIdService: deviceIdService,
          ),
        ),
      ],
      child: const App(),
    ),
  );
}
