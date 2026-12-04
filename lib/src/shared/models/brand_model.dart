import '../../core/utils/brand_name_formatter.dart';

int? _parseInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) {
    return int.tryParse(value);
  }
  return null;
}

class Brand {
  final int id;
  final String name;
  final String logo;
  final int service;
  final int tax;
  final bool packingFeeEnabled;
  final int packingFeeTier1;
  final int packingFeeTier2;
  final int packingFeeTier3;
  final List<String> category;

  Brand({
    required this.id,
    required this.name,
    required this.logo,
    required this.service,
    required this.tax,
    this.packingFeeEnabled = true,
    this.packingFeeTier1 = 3000,
    this.packingFeeTier2 = 5000,
    this.packingFeeTier3 = 7000,
    required this.category,
  });

  factory Brand.fromJson(Map<String, dynamic> json) {
    final rawEnabled = json['packing_fee_enabled'];
    final enabled = rawEnabled == null
        ? true
        : (rawEnabled == true || rawEnabled == 1 || rawEnabled.toString() == '1' || rawEnabled.toString() == 'true');
    return Brand(
      id: _parseInt(json['id']) ?? 0,
      name: formatBrandName(json['name']),
      logo: json['logo']?.toString() ?? '',
      service: _parseInt(json['service']) ?? 0,
      tax: _parseInt(json['tax']) ?? 10,
      packingFeeEnabled: enabled,
      packingFeeTier1: _parseInt(json['packing_fee_tier_1']) ?? 3000,
      packingFeeTier2: _parseInt(json['packing_fee_tier_2']) ?? 5000,
      packingFeeTier3: _parseInt(json['packing_fee_tier_3']) ?? 7000,
      category: (json['category'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? []);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'logo': logo,
      'service': service,
      'tax': tax,
      'packing_fee_enabled': packingFeeEnabled,
      'packing_fee_tier_1': packingFeeTier1,
      'packing_fee_tier_2': packingFeeTier2,
      'packing_fee_tier_3': packingFeeTier3,
      'category': category,
    };
  }

  // Helper getters
  double get servicePercentage => service / 100.0;
  double get taxPercentage => tax / 100.0;
}
