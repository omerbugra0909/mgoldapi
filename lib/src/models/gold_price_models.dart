class GoldPrice {
  const GoldPrice({
    required this.id,
    required this.pricePerGram,
    required this.effectiveFrom,
    required this.isActive,
    required this.createdAt,
    this.source,
  });

  final int id;
  final double pricePerGram;
  final DateTime effectiveFrom;
  final String? source;
  final bool isActive;
  final DateTime createdAt;

  factory GoldPrice.fromJson(Map<String, dynamic> json) {
    return GoldPrice(
      id: json['id'] as int? ?? json['Id'] as int? ?? 0,
      pricePerGram: (json['pricePerGram'] ?? json['PricePerGram'] ?? 0)
          .toDouble(),
      effectiveFrom: DateTime.parse(
        json['effectiveFrom'] as String? ??
            json['EffectiveFrom'] as String? ??
            DateTime.now().toUtc().toIso8601String(),
      ),
      source: json['source'] as String? ?? json['Source'] as String?,
      isActive: json['isActive'] as bool? ?? json['IsActive'] as bool? ?? false,
      createdAt: DateTime.parse(
        json['createdAt'] as String? ??
            json['CreatedAt'] as String? ??
            DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }
}

class GoldPricePayload {
  const GoldPricePayload({
    required this.pricePerGram,
    this.effectiveFrom,
    this.source,
    this.isActive = true,
  });

  final double pricePerGram;
  final DateTime? effectiveFrom;
  final String? source;
  final bool isActive;

  Map<String, dynamic> toJson() => {
    'pricePerGram': pricePerGram,
    'effectiveFrom': effectiveFrom?.toUtc().toIso8601String(),
    'source': source,
    'isActive': isActive,
  };
}
