import '../../../core/utils/script_detector.dart';

class SavedPage {
  const SavedPage({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.language,
    required this.isFavorite,
    required this.imagePath,
    required this.thumbPath,
    required this.text,
    required this.edited,
  });

  final int id;
  final String title;
  final int createdAt;
  final int updatedAt;
  final PageLanguage language;
  final bool isFavorite;
  final String imagePath;
  final String thumbPath;
  final String text;
  final bool edited;

  SavedPage copyWith({
    int? id,
    String? title,
    int? createdAt,
    int? updatedAt,
    PageLanguage? language,
    bool? isFavorite,
    String? imagePath,
    String? thumbPath,
    String? text,
    bool? edited,
  }) {
    return SavedPage(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      language: language ?? this.language,
      isFavorite: isFavorite ?? this.isFavorite,
      imagePath: imagePath ?? this.imagePath,
      thumbPath: thumbPath ?? this.thumbPath,
      text: text ?? this.text,
      edited: edited ?? this.edited,
    );
  }
}
