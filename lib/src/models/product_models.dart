enum ProductType {
  gold(1, 'Gold'),
  silver(2, 'Silver'),
  diamond(3, 'Diamond');

  const ProductType(this.value, this.label);

  final int value;
  final String label;

  static ProductType fromValue(Object? value) {
    final numeric = value is int ? value : int.tryParse(value.toString());
    return ProductType.values.firstWhere(
      (item) => item.value == numeric,
      orElse: () => ProductType.gold,
    );
  }
}

class ProductPricePreview {
  const ProductPricePreview({
    required this.productId,
    required this.productName,
    required this.productType,
    required this.weight,
    required this.purityRate,
    required this.goldPricePerGram,
    required this.materialCost,
    required this.laborCost,
    required this.laborCostPercentage,
    required this.additionalCost,
    required this.purchaseCost,
    required this.profitMarginPercentage,
    required this.recommendedSalePrice,
    required this.usesLiveGoldPrice,
  });

  final int productId;
  final String productName;
  final ProductType productType;
  final double weight;
  final double purityRate;
  final double goldPricePerGram;
  final double materialCost;
  final double laborCost;
  final double laborCostPercentage;
  final double additionalCost;
  final double purchaseCost;
  final double profitMarginPercentage;
  final double recommendedSalePrice;
  final bool usesLiveGoldPrice;

  factory ProductPricePreview.fromJson(Map<String, dynamic> json) {
    return ProductPricePreview(
      productId: json['productId'] as int? ?? json['ProductId'] as int? ?? 0,
      productName:
          json['productName'] as String? ??
          json['ProductName'] as String? ??
          '',
      productType: ProductType.fromValue(
        json['productType'] ?? json['ProductType'],
      ),
      weight: (json['weight'] ?? json['Weight'] ?? 0).toDouble(),
      purityRate: (json['purityRate'] ?? json['PurityRate'] ?? 0).toDouble(),
      goldPricePerGram:
          (json['goldPricePerGram'] ?? json['GoldPricePerGram'] ?? 0)
              .toDouble(),
      materialCost: (json['materialCost'] ?? json['MaterialCost'] ?? 0)
          .toDouble(),
      laborCost: (json['laborCost'] ?? json['LaborCost'] ?? 0).toDouble(),
      laborCostPercentage:
          (json['laborCostPercentage'] ?? json['LaborCostPercentage'] ?? 0)
              .toDouble(),
      additionalCost: (json['additionalCost'] ?? json['AdditionalCost'] ?? 0)
          .toDouble(),
      purchaseCost: (json['purchaseCost'] ?? json['PurchaseCost'] ?? 0)
          .toDouble(),
      profitMarginPercentage:
          (json['profitMarginPercentage'] ??
                  json['ProfitMarginPercentage'] ??
                  0)
              .toDouble(),
      recommendedSalePrice:
          (json['recommendedSalePrice'] ?? json['RecommendedSalePrice'] ?? 0)
              .toDouble(),
      usesLiveGoldPrice:
          json['usesLiveGoldPrice'] as bool? ??
          json['UsesLiveGoldPrice'] as bool? ??
          false,
    );
  }
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.type,
    required this.weight,
    required this.purityRate,
    required this.laborCost,
    required this.laborCostPercentage,
    required this.additionalCost,
    required this.profitMarginPercentage,
    required this.purchasePrice,
    required this.salePrice,
    required this.stockQuantity,
    this.currentPricing,
  });

  final int id;
  final String name;
  final ProductType type;
  final double weight;
  final double purityRate;
  final double laborCost;
  final double laborCostPercentage;
  final double additionalCost;
  final double profitMarginPercentage;
  final double purchasePrice;
  final double salePrice;
  final int stockQuantity;
  final ProductPricePreview? currentPricing;

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int? ?? json['Id'] as int? ?? 0,
      name: json['name'] as String? ?? json['Name'] as String? ?? '',
      type: ProductType.fromValue(json['type'] ?? json['Type']),
      weight: (json['weight'] ?? json['Weight'] ?? 0).toDouble(),
      purityRate: (json['purityRate'] ?? json['PurityRate'] ?? 0).toDouble(),
      laborCost: (json['laborCost'] ?? json['LaborCost'] ?? 0).toDouble(),
      laborCostPercentage:
          (json['laborCostPercentage'] ?? json['LaborCostPercentage'] ?? 0)
              .toDouble(),
      additionalCost: (json['additionalCost'] ?? json['AdditionalCost'] ?? 0)
          .toDouble(),
      profitMarginPercentage:
          (json['profitMarginPercentage'] ??
                  json['ProfitMarginPercentage'] ??
                  0)
              .toDouble(),
      purchasePrice: (json['purchasePrice'] ?? json['PurchasePrice'] ?? 0)
          .toDouble(),
      salePrice: (json['salePrice'] ?? json['SalePrice'] ?? 0).toDouble(),
      stockQuantity:
          json['stockQuantity'] as int? ?? json['StockQuantity'] as int? ?? 0,
      currentPricing:
          (json['currentPricing'] ?? json['CurrentPricing'])
              is Map<String, dynamic>
          ? ProductPricePreview.fromJson(
              (json['currentPricing'] ?? json['CurrentPricing'])
                  as Map<String, dynamic>,
            )
          : null,
    );
  }
}

class ProductPayload {
  const ProductPayload({
    required this.name,
    required this.type,
    required this.weight,
    required this.purityRate,
    required this.laborCost,
    required this.laborCostPercentage,
    required this.additionalCost,
    required this.profitMarginPercentage,
    required this.purchasePrice,
    required this.salePrice,
    required this.stockQuantity,
  });

  final String name;
  final ProductType type;
  final double weight;
  final double purityRate;
  final double laborCost;
  final double laborCostPercentage;
  final double additionalCost;
  final double profitMarginPercentage;
  final double purchasePrice;
  final double salePrice;
  final int stockQuantity;

  Map<String, dynamic> toJson() => {
    'name': name,
    'type': type.value,
    'weight': weight,
    'purityRate': purityRate,
    'laborCost': laborCost,
    'laborCostPercentage': laborCostPercentage,
    'additionalCost': additionalCost,
    'profitMarginPercentage': profitMarginPercentage,
    'purchasePrice': purchasePrice,
    'salePrice': salePrice,
    'stockQuantity': stockQuantity,
  };
}
