import '../../core/utils/date_x.dart';

/// A container that groups related tasks.
class Project {
  const Project({
    required this.id,
    required this.name,
    this.description = '',
    this.colorValue = 0xFF6C5CE7,
    this.iconKey = 'folder',
    required this.startDate,
    required this.deadline,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String description;

  /// Stored as an ARGB int so it can be persisted as a plain number.
  final int colorValue;
  final String iconKey;
  final DateTime startDate;
  final DateTime deadline;
  final DateTime createdAt;

  Project copyWith({
    String? name,
    String? description,
    int? colorValue,
    String? iconKey,
    DateTime? startDate,
    DateTime? deadline,
  }) => Project(
    id: id,
    name: name ?? this.name,
    description: description ?? this.description,
    colorValue: colorValue ?? this.colorValue,
    iconKey: iconKey ?? this.iconKey,
    startDate: startDate ?? this.startDate,
    deadline: deadline ?? this.deadline,
    createdAt: createdAt,
  );

  bool isOverdueAt(DateTime now) => dateOnly(deadline).isBefore(dateOnly(now));

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'colorValue': colorValue,
    'iconKey': iconKey,
    'startDate': startDate.toIso8601String(),
    'deadline': deadline.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory Project.fromJson(Map<String, dynamic> json) => Project(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    description: json['description'] as String? ?? '',
    colorValue: (json['colorValue'] as num?)?.toInt() ?? 0xFF6C5CE7,
    iconKey: json['iconKey'] as String? ?? 'folder',
    startDate:
        DateTime.tryParse(json['startDate'] as String? ?? '') ?? DateTime.now(),
    deadline:
        DateTime.tryParse(json['deadline'] as String? ?? '') ?? DateTime.now(),
    createdAt:
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
  );
}

/// A project together with its computed task statistics.
class ProjectSummary {
  const ProjectSummary({
    required this.project,
    required this.totalTasks,
    required this.completedTasks,
  });

  final Project project;
  final int totalTasks;
  final int completedTasks;

  double get progress =>
      totalTasks == 0 ? 0 : (completedTasks / totalTasks) * 100;

  int get progressPercent => progress.round();
}
