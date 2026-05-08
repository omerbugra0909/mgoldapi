enum TransactionType {
  buy(1, 'Buy'),
  sell(2, 'Sell');

  const TransactionType(this.value, this.label);

  final int value;
  final String label;

  static TransactionType fromValue(Object? value) {
    final numeric = value is int ? value : int.tryParse(value.toString());
    return TransactionType.values.firstWhere(
      (item) => item.value == numeric,
      orElse: () => TransactionType.buy,
    );
  }
}

class TransactionRecord {
  const TransactionRecord({
    required this.id,
    required this.productId,
    required this.productName,
    required this.type,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    required this.goldPricePerGramSnapshot,
    required this.productWeightSnapshot,
    required this.purityRateSnapshot,
    required this.materialCostSnapshot,
    required this.laborCostSnapshot,
    required this.laborCostPercentageSnapshot,
    required this.additionalCostSnapshot,
    required this.profitMarginPercentageSnapshot,
    required this.calculatedPurchasePriceSnapshot,
    required this.calculatedSalePriceSnapshot,
    required this.totalCostSnapshot,
    required this.profitOrLoss,
    required this.date,
    this.customerId,
    this.customerName,
  });

  final int id;
  final int productId;
  final String productName;
  final int? customerId;
  final String? customerName;
  final TransactionType type;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final double goldPricePerGramSnapshot;
  final double productWeightSnapshot;
  final double purityRateSnapshot;
  final double materialCostSnapshot;
  final double laborCostSnapshot;
  final double laborCostPercentageSnapshot;
  final double additionalCostSnapshot;
  final double profitMarginPercentageSnapshot;
  final double calculatedPurchasePriceSnapshot;
  final double calculatedSalePriceSnapshot;
  final double totalCostSnapshot;
  final double profitOrLoss;
  final DateTime date;

  factory TransactionRecord.fromJson(Map<String, dynamic> json) {
    return TransactionRecord(
      id: json['id'] as int? ?? json['Id'] as int? ?? 0,
      productId: json['productId'] as int? ?? json['ProductId'] as int? ?? 0,
      productName:
          json['productName'] as String? ??
          json['ProductName'] as String? ??
          '',
      customerId: json['customerId'] as int? ?? json['CustomerId'] as int?,
      customerName:
          json['customerName'] as String? ?? json['CustomerName'] as String?,
      type: TransactionType.fromValue(json['type'] ?? json['Type']),
      quantity: json['quantity'] as int? ?? json['Quantity'] as int? ?? 0,
      unitPrice: (json['unitPrice'] ?? json['UnitPrice'] ?? 0).toDouble(),
      totalPrice: (json['totalPrice'] ?? json['TotalPrice'] ?? 0).toDouble(),
      goldPricePerGramSnapshot:
          (json['goldPricePerGramSnapshot'] ??
                  json['GoldPricePerGramSnapshot'] ??
                  0)
              .toDouble(),
      productWeightSnapshot:
          (json['productWeightSnapshot'] ?? json['ProductWeightSnapshot'] ?? 0)
              .toDouble(),
      purityRateSnapshot:
          (json['purityRateSnapshot'] ?? json['PurityRateSnapshot'] ?? 0)
              .toDouble(),
      materialCostSnapshot:
          (json['materialCostSnapshot'] ?? json['MaterialCostSnapshot'] ?? 0)
              .toDouble(),
      laborCostSnapshot:
          (json['laborCostSnapshot'] ?? json['LaborCostSnapshot'] ?? 0)
              .toDouble(),
      laborCostPercentageSnapshot:
          (json['laborCostPercentageSnapshot'] ??
                  json['LaborCostPercentageSnapshot'] ??
                  0)
              .toDouble(),
      additionalCostSnapshot:
          (json['additionalCostSnapshot'] ??
                  json['AdditionalCostSnapshot'] ??
                  0)
              .toDouble(),
      profitMarginPercentageSnapshot:
          (json['profitMarginPercentageSnapshot'] ??
                  json['ProfitMarginPercentageSnapshot'] ??
                  0)
              .toDouble(),
      calculatedPurchasePriceSnapshot:
          (json['calculatedPurchasePriceSnapshot'] ??
                  json['CalculatedPurchasePriceSnapshot'] ??
                  0)
              .toDouble(),
      calculatedSalePriceSnapshot:
          (json['calculatedSalePriceSnapshot'] ??
                  json['CalculatedSalePriceSnapshot'] ??
                  0)
              .toDouble(),
      totalCostSnapshot:
          (json['totalCostSnapshot'] ?? json['TotalCostSnapshot'] ?? 0)
              .toDouble(),
      profitOrLoss: (json['profitOrLoss'] ?? json['ProfitOrLoss'] ?? 0)
          .toDouble(),
      date: DateTime.parse(
        json['date'] as String? ??
            json['Date'] as String? ??
            DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }
}

class TransactionPayload {
  const TransactionPayload({
    required this.productId,
    required this.type,
    required this.quantity,
    this.customerId,
    this.unitPrice,
    this.useLiveCalculatedPrice = true,
    this.date,
  });

  final int productId;
  final int? customerId;
  final TransactionType type;
  final int quantity;
  final double? unitPrice;
  final bool useLiveCalculatedPrice;
  final DateTime? date;

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'customerId': customerId,
    'type': type.value,
    'quantity': quantity,
    'unitPrice': unitPrice,
    'useLiveCalculatedPrice': useLiveCalculatedPrice,
    'date': date?.toUtc().toIso8601String(),
  };
}
