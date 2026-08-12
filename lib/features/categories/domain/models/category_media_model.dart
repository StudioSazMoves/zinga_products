// lib/features/categories/domain/models/category_media_model.dart

import 'package:equatable/equatable.dart';

enum MediaFormat { webp, png, svg, jpeg, mp4, webm }
enum MediaType { image, video }

/// Immutable Enterprise Media Model supporting WebP, PNG, SVG, and Future Video assets.
class CategoryMediaModel extends Equatable {
  final String mediaId;
  final String url;
  final String storagePath;
  final MediaFormat format;
  final MediaType mediaType;
  final String? altText;
  final int fileSizeBytes;
  final int? width;
  final int? height;
  final bool isThumbnailGenerated;
  final String? thumbnailUrl;

  const CategoryMediaModel({
    required this.mediaId,
    required this.url,
    required this.storagePath,
    required this.format,
    required this.mediaType,
    this.altText,
    required this.fileSizeBytes,
    this.width,
    this.height,
    this.isThumbnailGenerated = false,
    this.thumbnailUrl,
  });

  CategoryMediaModel copyWith({
    String? mediaId,
    String? url,
    String? storagePath,
    MediaFormat? format,
    MediaType? mediaType,
    String? altText,
    int? fileSizeBytes,
    int? width,
    int? height,
    bool? isThumbnailGenerated,
    String? thumbnailUrl,
  }) {
    return CategoryMediaModel(
      mediaId: mediaId ?? this.mediaId,
      url: url ?? this.url,
      storagePath: storagePath ?? this.storagePath,
      format: format ?? this.format,
      mediaType: mediaType ?? this.mediaType,
      altText: altText ?? this.altText,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      width: width ?? this.width,
      height: height ?? this.height,
      isThumbnailGenerated: isThumbnailGenerated ?? this.isThumbnailGenerated,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
    );
  }

  factory CategoryMediaModel.fromJson(Map<String, dynamic> json) {
    return CategoryMediaModel(
      mediaId: json['mediaId'] as String? ?? '',
      url: json['url'] as String? ?? '',
      storagePath: json['storagePath'] as String? ?? '',
      format: MediaFormat.values.firstWhere(
            (e) => e.name == json['format'],
        orElse: () => MediaFormat.webp,
      ),
      mediaType: MediaType.values.firstWhere(
            (e) => e.name == json['mediaType'],
        orElse: () => MediaType.image,
      ),
      altText: json['altText'] as String?,
      fileSizeBytes: json['fileSizeBytes'] as int? ?? 0,
      width: json['width'] as int?,
      height: json['height'] as int?,
      isThumbnailGenerated: json['isThumbnailGenerated'] as bool? ?? false,
      thumbnailUrl: json['thumbnailUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mediaId': mediaId,
      'url': url,
      'storagePath': storagePath,
      'format': format.name,
      'mediaType': mediaType.name,
      'altText': altText,
      'fileSizeBytes': fileSizeBytes,
      'width': width,
      'height': height,
      'isThumbnailGenerated': isThumbnailGenerated,
      'thumbnailUrl': thumbnailUrl,
    };
  }

  @override
  List<Object?> get props => [
    mediaId,
    url,
    storagePath,
    format,
    mediaType,
    altText,
    fileSizeBytes,
    width,
    height,
    isThumbnailGenerated,
    thumbnailUrl,
  ];
}