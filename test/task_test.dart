import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/domain/task.dart';
void main(){
  final date=DateTime(2026,12,1);
  final task=Task(id:'1',title:'Aprender Flutter',createdAt:date,priority:TaskPriority.high,dueDate:date);
  test('JSON conserva campos',(){final restored=Task.fromJson(task.toJson());expect(restored.toJson(),task.toJson());});
  test('vencimiento por día',(){expect(task.isOverdue(date),false);expect(task.isOverdue(date.add(const Duration(days:1))),true);});
  test('completada no vencida',(){expect(task.withStatus(TaskStatus.completed).isOverdue(date.add(const Duration(days:1))),false);});
  test('búsqueda y filtros combinados',(){expect(selectTasks([task],query:'flutter',priority:TaskPriority.high),[task]);expect(selectTasks([task],status:TaskStatus.completed),isEmpty);});
}
