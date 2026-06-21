import 'package:equatable/equatable.dart';

class StudySession extends Equatable {
  final String id;
  final String? subject;
  final int duration;
  final DateTime date;
  final DateTime createdAt;

  const StudySession({
    required this.id,
    this.subject,
    required this.duration,
    required this.date,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, subject, duration, date, createdAt];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'subject': subject,
      'duration': duration,
      'date': date.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory StudySession.fromMap(Map<String, dynamic> map) {
    return StudySession(
      id: map['id'] as String,
      subject: map['subject'] as String?,
      duration: map['duration'] as int,
      date: DateTime.parse(map['date'] as String),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}

class CodingProject extends Equatable {
  final String id;
  final String name;
  final String language;
  final String content;
  final String? folderId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CodingProject({
    required this.id,
    required this.name,
    this.language = 'dart',
    this.content = '',
    this.folderId,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id, name, language, content, folderId, createdAt, updatedAt,
      ];

  CodingProject copyWith({
    String? id,
    String? name,
    String? language,
    String? content,
    String? folderId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CodingProject(
      id: id ?? this.id,
      name: name ?? this.name,
      language: language ?? this.language,
      content: content ?? this.content,
      folderId: folderId ?? this.folderId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'language': language,
      'content': content,
      'folderId': folderId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory CodingProject.fromMap(Map<String, dynamic> map) {
    return CodingProject(
      id: map['id'] as String,
      name: map['name'] as String,
      language: map['language'] as String? ?? 'dart',
      content: map['content'] as String? ?? '',
      folderId: map['folderId'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }
}

class PomodoroSession extends Equatable {
  final String id;
  final int duration;
  final int breakDuration;
  final int completedPomodoros;
  final DateTime date;
  final DateTime createdAt;

  const PomodoroSession({
    required this.id,
    this.duration = 25,
    this.breakDuration = 5,
    this.completedPomodoros = 0,
    required this.date,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id, duration, breakDuration, completedPomodoros, date, createdAt,
      ];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'duration': duration,
      'breakDuration': breakDuration,
      'completedPomodoros': completedPomodoros,
      'date': date.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PomodoroSession.fromMap(Map<String, dynamic> map) {
    return PomodoroSession(
      id: map['id'] as String,
      duration: map['duration'] as int? ?? 25,
      breakDuration: map['breakDuration'] as int? ?? 5,
      completedPomodoros: map['completedPomodoros'] as int? ?? 0,
      date: DateTime.parse(map['date'] as String),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
