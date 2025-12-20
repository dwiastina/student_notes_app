enum Category { kuliah, organisasi, pribadi, lain }

class Note {
  final String title;
  final String content;
  final DateTime createdAt;
  final Category category;

  Note({
    required this.title,
    required this.content,
    required this.createdAt,
    required this.category,
  });

  // Konversi object Note ke Map untuk penyimpanan data
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'category': category.name,
    };
  }

  // Membuat object Note dari Map
  factory Note.fromMap(Map<String, dynamic> map) {
    final categoryStr = map['category'] as String? ?? 'lain';
    Category category;
    switch (categoryStr) {
      case 'kuliah':
        category = Category.kuliah;
        break;
      case 'organisasi':
        category = Category.organisasi;
        break;
      case 'pribadi':
        category = Category.pribadi;
        break;
      default:
        category = Category.lain;
    }

    final createdAtMillis = map['createdAt'];
    final createdAt = createdAtMillis is int
        ? DateTime.fromMillisecondsSinceEpoch(createdAtMillis)
        : DateTime.now();

    return Note(
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      createdAt: createdAt,
      category: category,
    );
  }

  // Membuat salinan object dengan field tertentu yang dapat diubah
  Note copyWith({
    String? title,
    String? content,
    DateTime? createdAt,
    Category? category,
  }) {
    return Note(
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      category: category ?? this.category,
    );
  }

  @override
  String toString() =>
      'Note(title: $title, content: $content, createdAt: $createdAt, category: $category)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Note &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          content == other.content &&
          createdAt == other.createdAt &&
          category == other.category;

  @override
  int get hashCode =>
      title.hashCode ^
      content.hashCode ^
      createdAt.hashCode ^
      category.hashCode;
}
