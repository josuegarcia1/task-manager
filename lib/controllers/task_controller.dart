import 'package:get/get.dart';
import '../data/task_repository.dart';
import '../domain/task.dart';

class TaskController extends GetxController {
  TaskController(this.repository);
  final TaskRepository repository;
  final tasks = <Task>[].obs;
  final query = ''.obs;
  final status = Rxn<TaskStatus>();
  final category = Rxn<TaskCategory>();
  final priority = Rxn<TaskPriority>();
  final busy = false.obs;
  final error = RxnString();
  final ready = false.obs;
  bool _loaded = false;
  int _sequence = 0;

  List<Task> get visible => selectTasks(tasks, query:query.value,status:status.value,category:category.value,priority:priority.value);
  int count(TaskStatus s) => tasks.where((t)=>t.status==s).length;
  double get progress => tasks.isEmpty ? 0 : count(TaskStatus.completed)/tasks.length;
  Future<void> initialize() async {
    busy.value = true;
    error.value = null;
    try {
      final saved = await repository.load();
      tasks.assignAll(saved ?? []);
      _loaded = true;
    } catch (_) {
      error.value = 'No se pudieron recuperar las tareas. Reintenta sin borrar los datos.';
      _loaded = false;
    } finally { busy.value = false; ready.value = true; }
  }
  String newId() => '${DateTime.now().microsecondsSinceEpoch}-${_sequence++}';
  Future<bool> save(Task task) async {
    if (task.title.trim().isEmpty) return false;
    final next = tasks.toList();
    final index = next.indexWhere((t)=>t.id==task.id);
    if (index == -1) { next.add(task); } else { next[index]=task; }
    return _commit(next);
  }
  Future<bool> remove(String id) => _commit(tasks.where((t)=>t.id!=id).toList());
  Future<bool> changeStatus(Task task, TaskStatus next) => save(task.withStatus(next));
  Future<bool> _commit(List<Task> next) async {
    if (busy.value || !_loaded) return false;
    busy.value = true;
    try {
      await repository.save(next);
      tasks.assignAll(next);
      error.value = null;
      return true;
    } catch (_) {
      error.value = 'No se guardó el cambio. Tus tareas anteriores se conservan.';
      return false;
    } finally { busy.value = false; }
  }
  void clearFilters() { query.value=''; status.value=null; category.value=null; priority.value=null; }
}
