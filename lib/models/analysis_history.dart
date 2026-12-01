import 'dart:ui';
import 'dart:convert';

class AnalysisHistory {
  final String id;
  final DateTime timestamp;
  final String imagePath;
  final String undertone;
  final int accuracy;
  final Color shadeColor;
  final String shadeName;

  AnalysisHistory({
    required this.id,
    required this.timestamp,
    required this.imagePath,
    required this.undertone,
    required this.accuracy,
    required this.shadeColor,
    required this.shadeName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'imagePath': imagePath,
      'undertone': undertone,
      'accuracy': accuracy,
      'shadeColor': shadeColor.value,
      'shadeName': shadeName,
    };
  }

  factory AnalysisHistory.fromMap(Map<String, dynamic> map) {
    return AnalysisHistory(
      id: map['id'] ?? '',
      timestamp: DateTime.parse(map['timestamp']),
      imagePath: map['imagePath'] ?? '',
      undertone: map['undertone'] ?? '',
      accuracy: map['accuracy']?.toInt() ?? 0,
      shadeColor: Color(map['shadeColor'] ?? 0xFF000000),
      shadeName: map['shadeName'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory AnalysisHistory.fromJson(String source) => AnalysisHistory.fromMap(json.decode(source));
}
