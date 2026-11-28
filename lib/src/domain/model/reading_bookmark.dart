class ReadingBookmark {
  const ReadingBookmark({
    required this.id,
    required this.itemIndex,
    required this.alignment,
    required this.physicalPage,
    required this.createdAt,
  });

  final String id;
  final int itemIndex;
  final double alignment;
  final int physicalPage;
  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'itemIndex': itemIndex,
      'alignment': alignment,
      'physicalPage': physicalPage,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ReadingBookmark.fromJson(Map<String, dynamic> json) {
    return ReadingBookmark(
      id: json['id'] as String,
      itemIndex: json['itemIndex'] as int,
      alignment: (json['alignment'] as num).toDouble(),
      physicalPage: json['physicalPage'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
