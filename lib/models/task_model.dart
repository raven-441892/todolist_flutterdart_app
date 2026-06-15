class Task {
  final String title;
  final DateTime date;
  final DateTime? startTime;
  final DateTime? endTime;
  final bool isCompleted; // final — mutation must go through copyWith

  const Task({
    required this.title,
    required this.date,
    this.startTime,
    this.endTime,
    this.isCompleted = false,
  });

  Task copyWith({
    String? title,
    DateTime? date,
    DateTime? startTime,
    DateTime? endTime,
    bool? isCompleted,
  }) {
    return Task(
      title: title ?? this.title,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}