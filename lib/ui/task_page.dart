import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/task_controller.dart';
import '../domain/task.dart';

String dateLabel(DateTime date) => '${date.day.toString().padLeft(2,'0')}/${date.month.toString().padLeft(2,'0')}/${date.year}';

class TaskPage extends GetView<TaskController> {
  const TaskPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar:AppBar(title:const Text('Task Manager'), centerTitle:false,
      actions:const [Padding(padding:EdgeInsets.only(right:20),child:Icon(Icons.checklist_rounded))]),
    floatingActionButton:FloatingActionButton.extended(onPressed:()=>showTaskEditor(context,controller),icon:const Icon(Icons.add),label:const Text('Nueva tarea')),
    body:SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:1100),child:Obx(() {
      if (!controller.ready.value) return const Center(child:CircularProgressIndicator());
      final list=controller.visible;
      return ListView(padding:const EdgeInsets.fromLTRB(20,16,20,100),children:[
        Text('Mi espacio de trabajo',style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w700)),
        const SizedBox(height:6), const Text('Organiza tus pendientes y avanza a tu ritmo.'), const SizedBox(height:24),
        Wrap(spacing:10,runSpacing:10,children:[
          _Metric('Total',controller.tasks.length,Icons.layers_outlined),
          _Metric('Pendientes',controller.count(TaskStatus.pending),Icons.radio_button_unchecked),
          _Metric('En progreso',controller.count(TaskStatus.inProgress),Icons.timelapse),
          _Metric('Completadas',controller.count(TaskStatus.completed),Icons.task_alt),
        ]),
        const SizedBox(height:16),Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('Progreso general · ${(controller.progress*100).round()}%'), const SizedBox(height:10),
          LinearProgressIndicator(value:controller.progress,borderRadius:BorderRadius.circular(10)),
        ]))), const SizedBox(height:20),
        if(controller.error.value!=null) Card(color:Theme.of(context).colorScheme.errorContainer,child:ListTile(title:Text(controller.error.value!),trailing:TextButton(onPressed:controller.busy.value?null:controller.initialize,child:const Text('Reintentar')))),
        if(controller.busy.value) const LinearProgressIndicator(),
        const SizedBox(height:12),
        SearchBar(hintText:'Buscar tareas',leading:const Icon(Icons.search),onChanged:(value)=>controller.query.value=value),
        const SizedBox(height:12),
        Wrap(spacing:8,runSpacing:8,children:[
          ChoiceChip(label:const Text('Todas'),selected:controller.status.value==null,onSelected:(_)=>controller.status.value=null),
          ...TaskStatus.values.map((s)=>ChoiceChip(label:Text(s.label),selected:controller.status.value==s,onSelected:(selected)=>controller.status.value=selected?s:null)),
        ]),const SizedBox(height:12),
        Wrap(spacing:12,runSpacing:12,children:[
          DropdownButton<TaskCategory?>(value:controller.category.value,hint:const Text('Categoría'),items:[const DropdownMenuItem<TaskCategory?>(value:null,child:Text('Todas las categorías')),...TaskCategory.values.map((c)=>DropdownMenuItem<TaskCategory?>(value:c,child:Text(c.label)))],onChanged:(v)=>controller.category.value=v),
          DropdownButton<TaskPriority?>(value:controller.priority.value,hint:const Text('Prioridad'),items:[const DropdownMenuItem<TaskPriority?>(value:null,child:Text('Todas las prioridades')),...TaskPriority.values.map((p)=>DropdownMenuItem<TaskPriority?>(value:p,child:Text(p.label)))],onChanged:(v)=>controller.priority.value=v),
        ]),const SizedBox(height:16),
        Text('Mis tareas · ${list.length}',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:8),
        if(list.isEmpty) Card(child:Padding(padding:const EdgeInsets.all(28),child:Column(children:[const Icon(Icons.inbox_outlined,size:40),const SizedBox(height:8),Text(controller.tasks.isEmpty?'Todavía no tienes tareas':'No hay tareas con estos filtros'),if(controller.tasks.isEmpty) TextButton(onPressed:()=>showTaskEditor(context,controller),child:const Text('Crear primera tarea'))]))),
        ...list.map((t)=>_TaskTile(task:t,controller:controller)),
      ]);
    })))));
}
class _Metric extends StatelessWidget {
  const _Metric(this.label,this.value,this.icon);
  final String label; final int value; final IconData icon;
  @override
  Widget build(BuildContext context)=>SizedBox(width:145,child:Card(child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:Theme.of(context).colorScheme.primary),const SizedBox(height:8),Text('$value',style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.bold)),Text(label)]))));
}
class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.task,required this.controller});
  final Task task; final TaskController controller;
  @override
  Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Checkbox(value:task.status==TaskStatus.completed,onChanged:controller.busy.value?null:(v)=>controller.changeStatus(task,v==true?TaskStatus.completed:TaskStatus.pending),semanticLabel:'Completar ${task.title}'),
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(task.title,style:Theme.of(context).textTheme.titleMedium?.copyWith(decoration:task.status==TaskStatus.completed?TextDecoration.lineThrough:null,fontWeight:FontWeight.w600)),
      if(task.description.isNotEmpty) Text(task.description),const SizedBox(height:8),
      Wrap(spacing:8,runSpacing:6,children:[Chip(label:Text(task.category.label)),Chip(label:Text('Prioridad ${task.priority.label}')),Chip(label:Text(task.status.label)),if(task.dueDate!=null) Chip(label:Text('${task.isOverdue(DateTime.now())?'Vencida: ':''}${dateLabel(task.dueDate!)}'))]),
    ])),PopupMenuButton<String>(tooltip:'Acciones de ${task.title}',enabled:!controller.busy.value,onSelected:(action) async {
      if(action=='edit') {await showTaskEditor(context,controller,task:task);}
      else if(action=='progress'){await controller.changeStatus(task,TaskStatus.inProgress);}
      else if(action=='pending'){await controller.changeStatus(task,TaskStatus.pending);}
      else if(action=='delete'){
        final confirm=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Eliminar tarea'),content:Text('¿Eliminar «${task.title}»?'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancelar')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Eliminar'))]));
        if(confirm==true) await controller.remove(task.id);
      }
    },itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('Editar')),PopupMenuItem(value:'progress',child:Text('En progreso')),PopupMenuItem(value:'pending',child:Text('Pendiente')),PopupMenuItem(value:'delete',child:Text('Eliminar'))])
  ])));
}

Future<void> showTaskEditor(BuildContext context,TaskController controller,{Task? task}) async {
  final title=TextEditingController(text:task?.title??'');
  final description=TextEditingController(text:task?.description??'');
  final priority=(task?.priority??TaskPriority.medium).obs;
  final category=(task?.category??TaskCategory.personal).obs;
  final status=(task?.status??TaskStatus.pending).obs;
  final due=Rxn<DateTime>(task?.dueDate);
  final formKey=GlobalKey<FormState>();
  try {
    await showDialog<void>(context:context,builder:(ctx)=>AlertDialog(title:Text(task==null?'Nueva tarea':'Editar tarea'),content:SizedBox(width:460,child:SingleChildScrollView(child:Form(key:formKey,child:Obx(()=>Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      TextFormField(controller:title,maxLength:100,decoration:const InputDecoration(labelText:'Título'),validator:(v)=>v==null||v.trim().isEmpty?'Escribe un título':null),const SizedBox(height:10),
      TextFormField(controller:description,maxLength:500,maxLines:3,decoration:const InputDecoration(labelText:'Descripción')),const SizedBox(height:10),
      DropdownButtonFormField<TaskCategory>(value:category.value,decoration:const InputDecoration(labelText:'Categoría'),items:TaskCategory.values.map((v)=>DropdownMenuItem(value:v,child:Text(v.label))).toList(),onChanged:(v){if(v!=null)category.value=v;}),const SizedBox(height:10),
      DropdownButtonFormField<TaskPriority>(value:priority.value,decoration:const InputDecoration(labelText:'Prioridad'),items:TaskPriority.values.map((v)=>DropdownMenuItem(value:v,child:Text(v.label))).toList(),onChanged:(v){if(v!=null)priority.value=v;}),const SizedBox(height:10),
      DropdownButtonFormField<TaskStatus>(value:status.value,decoration:const InputDecoration(labelText:'Estado'),items:TaskStatus.values.map((v)=>DropdownMenuItem(value:v,child:Text(v.label))).toList(),onChanged:(v){if(v!=null)status.value=v;}),const SizedBox(height:10),
      Row(children:[Expanded(child:OutlinedButton.icon(icon:const Icon(Icons.calendar_today),label:Text(due.value==null?'Fecha límite':dateLabel(due.value!)),onPressed:()async{final selected=await showDatePicker(context:ctx,initialDate:due.value??DateTime.now(),firstDate:DateTime(2000),lastDate:DateTime(2100));if(selected!=null)due.value=selected;})),if(due.value!=null)IconButton(tooltip:'Quitar fecha',onPressed:()=>due.value=null,icon:const Icon(Icons.close))]),
    ]))))),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancelar')),Obx(()=>FilledButton(onPressed:controller.busy.value?null:()async{
      if(!(formKey.currentState?.validate()??false))return;
      final ok=await controller.save(Task(id:task?.id??controller.newId(),title:title.text.trim(),description:description.text.trim(),createdAt:task?.createdAt??DateTime.now(),priority:priority.value,category:category.value,status:status.value,dueDate:due.value));
      if(ok&&ctx.mounted)Navigator.pop(ctx);
      else if(ctx.mounted)ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content:Text('No se pudo guardar la tarea')));
    },child:const Text('Guardar')))]));
  } finally {title.dispose();description.dispose();}
}
