class Task {
  final int id; // stable notification ID, generated once on creation
  final String title;
  final DateTime date;
  final DateTime? startTime;
  final DateTime? endTime;
  final bool isCompleted; // final — mutation must go through copyWith

  Task({
    int? id,
    required this.title,
    required this.date,
    this.startTime,
    this.endTime,
    this.isCompleted = false,
  }) : id = id ?? DateTime.now().microsecondsSinceEpoch.remainder(2147483647);
  // Notification IDs must fit in a 32-bit int, hence the remainder.

  Task copyWith({
    int? id,
    String? title,
    DateTime? date,
    DateTime? startTime,
    DateTime? endTime,
    bool? isCompleted,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}