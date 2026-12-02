import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'controllers/task_controller.dart';
import 'data/task_repository.dart';
import 'ui/task_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final prefs = await SharedPreferences.getInstance();
    final controller = Get.put(TaskController(LocalTaskRepository(prefs)));
    await controller.initialize();
    runApp(const TaskManagerApp());
  } catch (_) {
    runApp(const MaterialApp(home: Scaffold(body: Center(child: Text('No se pudo iniciar el almacenamiento local. Recarga la aplicación.')))));
  }
}
class TaskManagerApp extends StatelessWidget {
  const TaskManagerApp({super.key});
  @override
  Widget build(BuildContext context) => GetMaterialApp(
    title:'Task Manager', debugShowCheckedModeBanner:false,
    theme:ThemeData(useMaterial3:true, colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xFF35645B)),
      scaffoldBackgroundColor:const Color(0xFFF5F7F5),
      inputDecorationTheme:const InputDecorationTheme(border:OutlineInputBorder())),
    home:const TaskPage());
}
