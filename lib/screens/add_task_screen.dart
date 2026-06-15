import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../bloc/task/task_bloc.dart';
import '../models/task_model.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _titleController = TextEditingController();

  DateTime? _selectedDate;
  DateTime? _startTime;
  DateTime? _endTime;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  Future<void> _pickStartTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time != null) {
      final base = _selectedDate ?? DateTime.now();
      setState(() {
        _startTime = DateTime(
          base.year, base.month, base.day, time.hour, time.minute,
        );
        // Clear end time if it's now before the new start time
        if (_endTime != null && !_endTime!.isAfter(_startTime!)) {
          _endTime = null;
        }
      });
    }
  }

  Future<void> _pickEndTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _startTime != null
          ? TimeOfDay.fromDateTime(_startTime!)
          : TimeOfDay.now(),
    );
    if (time != null) {
      final base = _selectedDate ?? DateTime.now();
      final picked = DateTime(
        base.year, base.month, base.day, time.hour, time.minute,
      );

      // Validate end time is after start time
      if (_startTime != null && !picked.isAfter(_startTime!)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('End time must be after start time')),
          );
        }
        return;
      }

      setState(() => _endTime = picked);
    }
  }

  void _saveTask() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a task title')),
      );
      return;
    }

    final task = Task(
      title: title,
      date: _selectedDate ?? DateTime.now(),
      startTime: _startTime,
      endTime: _endTime,
    );

    context.read<TaskBloc>().add(AddTaskEvent(task));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Task')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Task Title *',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // Date picker row
            _PickerRow(
              label: 'Date',
              value: _selectedDate == null
                  ? 'Not set (uses today)'
                  : DateFormat('dd MMM yyyy').format(_selectedDate!),
              onTap: _pickDate,
            ),

            const SizedBox(height: 8),

            // Start time picker row
            _PickerRow(
              label: 'Start Time',
              value: _startTime == null
                  ? 'Not set'
                  : DateFormat('hh:mm a').format(_startTime!),
              onTap: _pickStartTime,
            ),

            const SizedBox(height: 8),

            // End time picker row (only enabled if start time is set)
            _PickerRow(
              label: 'End Time',
              value: _endTime == null
                  ? 'Not set'
                  : DateFormat('hh:mm a').format(_endTime!),
              onTap: _pickEndTime,
              hint: _startTime == null ? 'Set start time first' : null,
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveTask,
                child: const Text('Save Task'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A reusable row widget for date/time pickers
class _PickerRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;
  final String? hint;

  const _PickerRow({
    required this.label,
    required this.value,
    required this.onTap,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        ElevatedButton(
          onPressed: onTap,
          child: Text(label),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(value),
            if (hint != null)
              Text(
                hint!,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
          ],
        ),
      ],
    );
  }
}