class ProfitLossByProduct {
  const ProfitLossByProduct({
    required this.productId,
    required this.productName,
    required this.profitOrLoss,
    required this.revenue,
    required this.cost,
  });

  final int productId;
  final String productName;
  final double profitOrLoss;
  final double revenue;
  final double cost;

  factory ProfitLossByProduct.fromJson(Map<String, dynamic> json) {
    return ProfitLossByProduct(
      productId: json['productId'] as int? ?? json['ProductId'] as int? ?? 0,
      productName:
          json['productName'] as String? ??
          json['ProductName'] as String? ??
          '',
      profitOrLoss: (json['profitOrLoss'] ?? json['ProfitOrLoss'] ?? 0)
          .toDouble(),
      revenue: (json['revenue'] ?? json['Revenue'] ?? 0).toDouble(),
      cost: (json['cost'] ?? json['Cost'] ?? 0).toDouble(),
    );
  }
}

class ProfitLossSummary {
  const ProfitLossSummary({
    required this.totalRevenue,
    required this.totalCostOfSoldGoods,
    required this.totalMaterialCostOfSales,
    required this.totalLaborCostOfSales,
    required this.totalAdditionalCostOfSales,
    required this.totalInvestmentAmount,
    required this.inventoryEstimatedCost,
    required this.inventoryEstimatedRevenue,
    required this.netProfitOrLoss,
    required this.totalSalesTransactions,
    required this.totalBuyTransactions,
    required this.productBreakdown,
  });

  final double totalRevenue;
  final double totalCostOfSoldGoods;
  final double totalMaterialCostOfSales;
  final double totalLaborCostOfSales;
  final double totalAdditionalCostOfSales;
  final double totalInvestmentAmount;
  final double inventoryEstimatedCost;
  final double inventoryEstimatedRevenue;
  final double netProfitOrLoss;
  final int totalSalesTransactions;
  final int totalBuyTransactions;
  final List<ProfitLossByProduct> productBreakdown;

  factory ProfitLossSummary.fromJson(Map<String, dynamic> json) {
    return ProfitLossSummary(
      totalRevenue: (json['totalRevenue'] ?? json['TotalRevenue'] ?? 0)
          .toDouble(),
      totalCostOfSoldGoods:
          (json['totalCostOfSoldGoods'] ?? json['TotalCostOfSoldGoods'] ?? 0)
              .toDouble(),
      totalMaterialCostOfSales:
          (json['totalMaterialCostOfSales'] ??
                  json['TotalMaterialCostOfSales'] ??
                  0)
              .toDouble(),
      totalLaborCostOfSales:
          (json['totalLaborCostOfSales'] ?? json['TotalLaborCostOfSales'] ?? 0)
              .toDouble(),
      totalAdditionalCostOfSales:
          (json['totalAdditionalCostOfSales'] ??
                  json['TotalAdditionalCostOfSales'] ??
                  0)
              .toDouble(),
      totalInvestmentAmount:
          (json['totalInvestmentAmount'] ?? json['TotalInvestmentAmount'] ?? 0)
              .toDouble(),
      inventoryEstimatedCost:
          (json['inventoryEstimatedCost'] ??
                  json['InventoryEstimatedCost'] ??
                  0)
              .toDouble(),
      inventoryEstimatedRevenue:
          (json['inventoryEstimatedRevenue'] ??
                  json['InventoryEstimatedRevenue'] ??
                  0)
              .toDouble(),
      netProfitOrLoss: (json['netProfitOrLoss'] ?? json['NetProfitOrLoss'] ?? 0)
          .toDouble(),
      totalSalesTransactions:
          json['totalSalesTransactions'] as int? ??
          json['TotalSalesTransactions'] as int? ??
          0,
      totalBuyTransactions:
          json['totalBuyTransactions'] as int? ??
          json['TotalBuyTransactions'] as int? ??
          0,
      productBreakdown:
          ((json['productBreakdown'] ?? json['ProductBreakdown'])
                      as List<dynamic>? ??
                  const [])
              .whereType<Map<String, dynamic>>()
              .map(ProfitLossByProduct.fromJson)
              .toList(),
    );
  }
}
