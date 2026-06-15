import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../bloc/task/task_bloc.dart';
import '../models/task_model.dart';
import '../screens/add_task_screen.dart';
import '../services/permission_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _notifGranted = false;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    final granted = await PermissionService.isNotificationGranted();
    setState(() => _notifGranted = granted);

    // Show in-app banner if not granted yet
    if (!granted && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showNotifBanner();
      });
    }
  }

  void _showNotifBanner() {
    ScaffoldMessenger.of(context).showMaterialBanner(
      MaterialBanner(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        content: const Text('Enable notifications to get task reminders.'),
        leading: const Icon(Icons.notifications_outlined),
        actions: [
          TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
            },
            child: const Text('Later'),
          ),
          TextButton(
            onPressed: () async {
              ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
              final granted =
              await PermissionService.requestNotificationPermission();
              setState(() => _notifGranted = granted);
            },
            child: const Text('Enable'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('To-Do App'),
        actions: [
          // Bell icon shows grant state
          IconButton(
            icon: Icon(
              _notifGranted
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_off_outlined,
            ),
            tooltip: _notifGranted ? 'Notifications on' : 'Notifications off',
            onPressed: () async {
              final granted =
              await PermissionService.requestNotificationPermission();
              setState(() => _notifGranted = granted);
            },
          ),
        ],
      ),

      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          final List<Task> tasks =
          state is TaskLoaded ? state.tasks : [];

          if (tasks.isEmpty) {
            return const Center(child: Text('No tasks yet'));
          }

          return ListView.builder(
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];

              return ListTile(
                title: Text(
                  task.title,
                  style: TextStyle(
                    decoration: task.isCompleted
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
                subtitle: Text(
                  '${DateFormat('dd MMM yyyy').format(task.date)}\n'
                      '${task.startTime == null ? 'No start time' : DateFormat('hh:mm a').format(task.startTime!)}'
                      ' — '
                      '${task.endTime == null ? 'No end time' : DateFormat('hh:mm a').format(task.endTime!)}',
                ),
                trailing: Checkbox(
                  value: task.isCompleted,
                  onChanged: (_) {
                    context.read<TaskBloc>().add(ToggleTaskEvent(index));
                  },
                ),
                onLongPress: () {
                  context.read<TaskBloc>().add(DeleteTaskEvent(index));
                },
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTaskScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}