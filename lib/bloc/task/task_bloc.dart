import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:to_do_app/models/task_model.dart';
import '../../services/notification_service.dart';

part 'task_state.dart';
part 'task_event.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final List<Task> _tasks = [];

  TaskBloc() : super(TaskInitial()) {

    on<AddTaskEvent>((event, emit) {
      _tasks.add(event.task);
      emit(TaskLoaded(List.from(_tasks)));

      final task = event.task;
      print('Task added: ${task.title}, startTime: ${task.startTime}');
      if (task.startTime != null && task.startTime!.isAfter(DateTime.now())) {
        print('Scheduling notification...');
        NotificationService.scheduleNotification(
          id: task.hashCode,
          title: 'Task Reminder',
          body: task.title,
          scheduledTime: task.startTime!,
        );
      }
      else {
        print('No notification: startTime=${task.startTime}'); // ADD THIS
      }
    });

    on<DeleteTaskEvent>((event, emit) {
      _tasks.removeAt(event.index);
      emit(TaskLoaded(List.from(_tasks)));
    });

    on<ToggleTaskEvent>((event, emit) {
      _tasks[event.index] = _tasks[event.index].copyWith(
        isCompleted: !_tasks[event.index].isCompleted,
      );
      emit(TaskLoaded(List.from(_tasks)));
    });
  }
}