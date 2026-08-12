// lib/features/products/domain/models/media/product_document_model.dart

import 'package:equatable/equatable.dart';

enum DocumentType { productPdf, certificate, labReport, instructionPdf, other }

/// Represents official documents attached to a product (e.g., FDA certs, Lab tests).
class ProductDocumentModel extends Equatable {
  final String documentId;
  final String url;
  final String title;
  final DocumentType type;
  final String fileExtension; // e.g., "pdf", "docx"
  final int fileSizeKb;

  const ProductDocumentModel({
    required this.documentId,
    required this.url,
    required this.title,
    required this.type,
    required this.fileExtension,
    this.fileSizeKb = 0,
  });

  ProductDocumentModel copyWith({
    String? documentId,
    String? url,
    String? title,
    DocumentType? type,
    String? fileExtension,
    int? fileSizeKb,
  }) {
    return ProductDocumentModel(
      documentId: documentId ?? this.documentId,
      url: url ?? this.url,
      title: title ?? this.title,
      type: type ?? this.type,
      fileExtension: fileExtension ?? this.fileExtension,
      fileSizeKb: fileSizeKb ?? this.fileSizeKb,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'documentId': documentId,
      'url': url,
      'title': title,
      'type': type.name,
      'fileExtension': fileExtension,
      'fileSizeKb': fileSizeKb,
    };
  }

  factory ProductDocumentModel.fromJson(Map<String, dynamic> json) {
    return ProductDocumentModel(
      documentId: json['documentId'] as String? ?? '',
      url: json['url'] as String? ?? '',
      title: json['title'] as String? ?? '',
      type: DocumentType.values.firstWhere(
            (e) => e.name == json['type'],
        orElse: () => DocumentType.other,
      ),
      fileExtension: json['fileExtension'] as String? ?? 'pdf',
      fileSizeKb: json['fileSizeKb'] as int? ?? 0,
    );
  }

  @override
  List<Object?> get props => [
    documentId,
    url,
    title,
    type,
    fileExtension,
    fileSizeKb,
  ];
}