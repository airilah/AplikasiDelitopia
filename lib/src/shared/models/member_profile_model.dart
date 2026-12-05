double _parseDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

int _parseInt(dynamic value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

class UserLevel {
  final int? id;
  final String name;
  final String? icon;
  final String? color;
  final double minPurchase;
  final int minPoints;
  final int levelUpBonusPoints;
  final double birthdayDiscountPercentage;
  final int birthdayVoucherValidityDays;
  final List<String> benefits;

  UserLevel({
    this.id,
    required this.name,
    this.icon,
    this.color,
    this.minPurchase = 0,
    this.minPoints = 0,
    this.levelUpBonusPoints = 0,
    this.birthdayDiscountPercentage = 5,
    this.birthdayVoucherValidityDays = 7,
    this.benefits = const [],
  });

  factory UserLevel.fromJson(Map<String, dynamic> json) {
    final rawBenefits = json['benefits'];
    final benefitsList = rawBenefits is List
        ? rawBenefits.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList()
        : const <String>[];

    return UserLevel(
      id: json['id'] == null ? null : _parseInt(json['id']),
      name: json['name']?.toString() ?? 'Bronze',
      icon: json['icon']?.toString(),
      color: json['color']?.toString(),
      minPurchase: _parseDouble(json['min_purchase']),
      minPoints: _parseInt(json['min_points']),
      levelUpBonusPoints: _parseInt(json['level_up_bonus_points']),
      birthdayDiscountPercentage: json['birthday_discount_percentage'] != null
          ? _parseDouble(json['birthday_discount_percentage'])
          : 5,
      birthdayVoucherValidityDays: json['birthday_voucher_validity_days'] != null
          ? _parseInt(json['birthday_voucher_validity_days'])
          : 7,
      benefits: benefitsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'color': color,
      'min_purchase': minPurchase,
      'min_points': minPoints,
      'level_up_bonus_points': levelUpBonusPoints,
      'birthday_discount_percentage': birthdayDiscountPercentage,
      'birthday_voucher_validity_days': birthdayVoucherValidityDays,
      'benefits': benefits,
    };
  }
}

class MemberLevelProgress {
  final UserLevel currentLevel;
  final UserLevel? nextLevel;
  final double totalSpent;
  final double percentage;
  final double remainingAmount;
  final String? levelCycleStartedAt;
  final String? levelCycleExpiresAt;
  final int? levelCycleDaysRemaining;
  final int levelExpMonths;
  final bool levelExpEnabled;
  final double levelResetBaseAmount;
  final String pointExpiryLabelId;
  final String pointExpiryLabelEn;
  final List<UserLevel> levels;

  MemberLevelProgress({
    required this.currentLevel,
    this.nextLevel,
    required this.totalSpent,
    required this.percentage,
    required this.remainingAmount,
    this.levelCycleStartedAt,
    this.levelCycleExpiresAt,
    this.levelCycleDaysRemaining,
    this.levelExpMonths = 12,
    this.levelExpEnabled = true,
    this.levelResetBaseAmount = 0,
    this.pointExpiryLabelId = '3 bulan',
    this.pointExpiryLabelEn = '3 months',
    required this.levels,
  });

  factory MemberLevelProgress.fromJson(Map<String, dynamic> json) {
    final pointPolicy = json['point_expiry_policy'] is Map
        ? (json['point_expiry_policy'] as Map).cast<String, dynamic>()
        : const <String, dynamic>{};

    return MemberLevelProgress(
      currentLevel: json['current_level'] is Map
          ? UserLevel.fromJson(json['current_level'] as Map<String, dynamic>)
          : UserLevel(name: json['current_level']?.toString() ?? 'Bronze'),
      nextLevel: json['next_level'] is Map
          ? UserLevel.fromJson(json['next_level'] as Map<String, dynamic>)
          : null,
      totalSpent: _parseDouble(json['total_spent']),
      percentage: _parseDouble(json['percentage']),
      remainingAmount: _parseDouble(json['remaining_amount']),
      levelCycleStartedAt: json['level_cycle_started_at']?.toString(),
      levelCycleExpiresAt: json['level_cycle_expires_at']?.toString(),
      levelCycleDaysRemaining: json['level_cycle_days_remaining'] == null
          ? null
          : _parseInt(json['level_cycle_days_remaining']),
      levelExpMonths: json['level_exp_months'] != null
          ? _parseInt(json['level_exp_months'])
          : 12,
      levelExpEnabled: json['level_exp_enabled'] != false,
      levelResetBaseAmount: _parseDouble(json['level_reset_base_amount']),
      pointExpiryLabelId: pointPolicy['label_id']?.toString() ?? '3 bulan',
      pointExpiryLabelEn: pointPolicy['label_en']?.toString() ?? '3 months',
      levels: (json['levels'] as List?)
              ?.whereType<Map>()
              .map((level) => UserLevel.fromJson(level.cast<String, dynamic>()))
              .toList() ??
          const []);
  }
}

class MemberProfileUser {
  final int id;
  final String name;
  final String phoneNumber;
  final String email;
  final String memberCode;
  final int point;
  final UserLevel userLevel;
  final int totalOrders;
  final double totalSpent;
  final MemberLevelProgress? levelProgress;

  MemberProfileUser({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.email,
    required this.memberCode,
    required this.point,
    required this.userLevel,
    this.totalOrders = 0,
    this.totalSpent = 0,
    this.levelProgress,
  });

  factory MemberProfileUser.fromJson(Map<String, dynamic> json) {
    // Handle user_level - can be String or Map
    UserLevel userLevel;
    if (json['user_level'] is String) {
      // Backend returns simple string like "Bronze"
      userLevel = UserLevel(name: json['user_level'] as String);
    } else if (json['user_level'] is Map) {
      // Backend returns full object with icon/color
      userLevel = UserLevel.fromJson(json['user_level'] as Map<String, dynamic>);
    } else if (json['level'] is Map) {
      userLevel = UserLevel.fromJson(json['level'] as Map<String, dynamic>);
    } else {
      // Fallback
      userLevel = UserLevel(name: 'Bronze');
    }
    
    return MemberProfileUser(
      id: _parseInt(json['id']),
      name: json['name']?.toString() ?? '',
      phoneNumber: json['phone_number']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      memberCode: json['member_code']?.toString() ?? '',
      point: _parseInt(json['point']),
      userLevel: userLevel,
      totalOrders: _parseInt(json['total_orders']),
      totalSpent: _parseDouble(json['total_spent']),
      levelProgress: json['level_progress'] is Map
          ? MemberLevelProgress.fromJson(
              json['level_progress'] as Map<String, dynamic>)
          : null);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone_number': phoneNumber,
      'email': email,
      'member_code': memberCode,
      'point': point,
      'user_level': userLevel.toJson(),
      'total_orders': totalOrders,
      'total_spent': totalSpent,
    };
  }
}

class MemberProfile {
  final MemberProfileUser user;
  final String qrData;
  final MemberLevelProgress? levelProgress;

  MemberProfile({
    required this.user,
    required this.qrData,
    this.levelProgress,
  });

  factory MemberProfile.fromJson(Map<String, dynamic> json) {
    final user = MemberProfileUser.fromJson(json['user'] as Map<String, dynamic>);
    return MemberProfile(
      user: user,
      qrData: json['qr_data']?.toString() ?? '',
      levelProgress: json['level_progress'] is Map
          ? MemberLevelProgress.fromJson(
              json['level_progress'] as Map<String, dynamic>)
          : user.levelProgress);
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'qr_data': qrData,
    };
  }
}
