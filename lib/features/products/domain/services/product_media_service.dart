// lib/features/products/domain/services/product_media_service.dart

import 'dart:io';
import '../models/media/product_image_model.dart';
import '../models/media/product_document_model.dart';
import '../models/media/product_video_model.dart';

abstract class ProductMediaService {
  Future<ProductImageModel> uploadProductImage({
    required String productId,
    required File imageFile,
    required bool isMain,
    String altText = '',
  });

  Future<ProductDocumentModel> uploadProductDocument({
    required String productId,
    required File documentFile,
    required String title,
    required DocumentType type,
  });

  Future<ProductVideoModel> linkProductVideo({
    required String productId,
    required String videoUrl,
    required String title,
  });

  Future<void> deleteMedia(String mediaUrl);

  Future<void> updateImageDisplayOrder(String productId, List<ProductImageModel> reorderedImages);
}