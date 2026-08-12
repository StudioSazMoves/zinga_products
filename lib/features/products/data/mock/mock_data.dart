// lib/features/products/data/mock/mock_data.dart

import '../../domain/models/product_model.dart';
import '../../domain/models/product_status.dart';
import '../../domain/models/product_variant_model.dart';
import '../../domain/models/product_price_model.dart';
import '../../domain/models/product_constants.dart';

final List<ProductModel> dummyProducts = [
  ProductModel(
    productId: 'PROD_1001',
    productCode: 'MOR-PWD',
    sku: 'ZINGA-MOR-001',
    productNameEnglish: 'Organic Moringa Powder',
    productNameSinhala: 'කාබනික මුරුංගා කුඩු',
    scientificName: 'Moringa oleifera',
    brand: ProductConstants.defaultBrand,
    categoryId: 'CAT_SUPERFOODS',
    description: '100% pure organic Moringa leaf powder. Rich in antioxidants, vitamins, and minerals. Sustainably sourced from Sri Lanka.',
    status: ProductStatus.active,
    createdBy: 'AdminUser',
    createdDate: DateTime.now().subtract(const Duration(days: 10)),
    variants: [
      const ProductVariantModel(
        variantId: 'VAR_1001_A',
        sku: 'ZINGA-MOR-100G',
        variantName: '100g Stand-up Pouch',
        unit: 'g',
        unitValue: 100,
        stockQuantity: 250,
        pricing: ProductPriceModel(costPrice: 450, wholesalePrice: 600, retailPrice: 850),
      ),
      const ProductVariantModel(
        variantId: 'VAR_1001_B',
        sku: 'ZINGA-MOR-500G',
        variantName: '500g Bulk Pack',
        unit: 'g',
        unitValue: 500,
        stockQuantity: 50,
        pricing: ProductPriceModel(costPrice: 1800, wholesalePrice: 2400, retailPrice: 3500),
      ),
    ],
  ),
  ProductModel(
    productId: 'PROD_1002',
    productCode: 'CIN-STK',
    sku: 'ZINGA-CIN-002',
    productNameEnglish: 'Premium Ceylon Cinnamon Sticks',
    productNameSinhala: 'කුරුඳු කූරු (Alba Grade)',
    scientificName: 'Cinnamomum verum',
    brand: ProductConstants.defaultBrand,
    categoryId: 'CAT_SPICES',
    description: 'True Ceylon Cinnamon sticks, Alba grade. Lowest coumarin levels, perfect for daily use and export.',
    status: ProductStatus.active,
    createdBy: 'AdminUser',
    createdDate: DateTime.now().subtract(const Duration(days: 5)),
    variants: [
      const ProductVariantModel(
        variantId: 'VAR_1002_A',
        sku: 'ZINGA-CIN-250G',
        variantName: '250g Export Carton',
        unit: 'g',
        unitValue: 250,
        stockQuantity: 120,
        pricing: ProductPriceModel(costPrice: 1200, wholesalePrice: 1800, retailPrice: 2500, exportPrice: 3200),
      ),
    ],
  ),
  ProductModel(
    productId: 'PROD_1003',
    productCode: 'ASH-CAP',
    sku: 'ZINGA-ASH-003',
    productNameEnglish: 'Ashwagandha Root Extract',
    productNameSinhala: 'අශ්වගන්ධ කරල්',
    scientificName: 'Withania somnifera',
    brand: 'Zinga Wellness',
    categoryId: 'CAT_SUPPLEMENTS',
    description: 'High-potency Ashwagandha root extract capsules for stress relief and vitality.',
    status: ProductStatus.outOfStock, // මේක Out of Stock විදිහට පෙන්නයි
    createdBy: 'AdminUser',
    createdDate: DateTime.now().subtract(const Duration(days: 2)),
    variants: [
      const ProductVariantModel(
        variantId: 'VAR_1003_A',
        sku: 'ZINGA-ASH-60C',
        variantName: '60 Capsules Bottle',
        unit: 'capsules',
        unitValue: 60,
        stockQuantity: 0,
        pricing: ProductPriceModel(costPrice: 800, wholesalePrice: 1200, retailPrice: 1800),
      ),
    ],
  ),
  ProductModel(
    productId: 'PROD_1004',
    productCode: 'HAIR-OIL',
    sku: 'ZINGA-OIL-004',
    productNameEnglish: 'Herbal Hair Growth Oil',
    productNameSinhala: 'නීල්‍යාදී තෛලය',
    brand: 'Zinga Beauty',
    categoryId: 'CAT_COSMETICS',
    description: 'Traditional Ayurvedic hair oil infused with Gotu Kola, Mukunuwenna, and Amla for hair growth.',
    status: ProductStatus.draft, // මේක Draft විදිහට පෙන්නයි
    createdBy: 'AdminUser',
    createdDate: DateTime.now(),
    variants: const [],
  ),
];