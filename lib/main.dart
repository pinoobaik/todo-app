import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'views/home_screen.dart';
import 'viewmodels/task_viewmodel.dart';
import 'services/task_storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);

  final storageService = TaskStorageService();
  await storageService.init();

  runApp(
    MultiProvider(
      providers: [
        Provider<TaskStorageService>.value(value: storageService),
        ChangeNotifierProvider(
          create: (_) => TaskViewModel(storageService)..loadTasks(),
        ),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}