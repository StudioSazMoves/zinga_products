import 'package:equatable/equatable.dart';

/// Immutable model representing category visual media assets.
class CategoryImageModel extends Equatable {
  final String id;
  final String url;
  final String? altText;
  final String? storagePath;

  const CategoryImageModel({
    required this.id,
    required this.url,
    this.altText,
    this.storagePath,
  });

  CategoryImageModel copyWith({
    String? id,
    String? url,
    String? altText,
    String? storagePath,
  }) {
    return CategoryImageModel(
      id: id ?? this.id,
      url: url ?? this.url,
      altText: altText ?? this.altText,
      storagePath: storagePath ?? this.storagePath,
    );
  }

  factory CategoryImageModel.fromJson(Map<String, dynamic> json) {
    return CategoryImageModel(
      id: json['id'] as String? ?? '',
      url: json['url'] as String? ?? '',
      altText: json['altText'] as String?,
      storagePath: json['storagePath'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'url': url,
      'altText': altText,
      'storagePath': storagePath,
    };
  }

  @override
  List<Object?> get props => [id, url, altText, storagePath];
}