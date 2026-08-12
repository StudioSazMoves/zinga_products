// lib/features/products/domain/services/product_variant_service.dart

import '../models/models/measurements/measurement_model.dart';
import '../models/product_variant_model.dart';
import '../models/product_price_model.dart';
import '../models/product_barcode_model.dart';

abstract class ProductVariantService {
  Future<ProductVariantModel> createVariant({
    required String productId,
    required ProductVariantModel variant,
  });

  Future<ProductVariantModel> updateVariant({
    required String productId,
    required ProductVariantModel variant,
  });

  Future<void> deleteVariant({
    required String productId,
    required String variantId,
  });

  Future<void> updateStockQuantity({
    required String productId,
    required String variantId,
    required int newQuantity,
  });

  Future<void> updatePricing({
    required String productId,
    required String variantId,
    required ProductPriceModel pricing,
  });

  Future<void> updateBarcode({
    required String productId,
    required String variantId,
    required ProductBarcodeModel barcode,
  });

  // මේ Function එක නිසා තමයි MeasurementModel එක Import කරන්න ඕනේ
  Future<void> updateMeasurements({
    required String productId,
    required String variantId,
    required MeasurementModel measurement,
  });

  Future<List<ProductVariantModel>> getVariantsByProductId(String productId);
}