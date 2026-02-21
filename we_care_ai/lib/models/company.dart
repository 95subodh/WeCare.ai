import 'package:cloud_firestore/cloud_firestore.dart';

/// Company model for multi-tenant SaaS architecture
class Company {
  final String id;
  final String name;
  final String? logoUrl;
  final String? primaryColor;
  final String? secondaryColor;
  final SubscriptionPlan plan;
  final DateTime createdAt;
  final int maxCaregivers;
  final int currentCaregivers;
  final BillingInfo? billingInfo;
  final bool isActive;

  Company({
    required this.id,
    required this.name,
    this.logoUrl,
    this.primaryColor,
    this.secondaryColor,
    required this.plan,
    required this.createdAt,
    required this.maxCaregivers,
    required this.currentCaregivers,
    this.billingInfo,
    required this.isActive,
  });

  /// Factory constructor to create Company from Firestore document
  factory Company.fromMap(Map<String, dynamic> map, String id) {
    return Company(
      id: id,
      name: map['name'] ?? '',
      logoUrl: map['logoUrl'],
      primaryColor: map['primaryColor'],
      secondaryColor: map['secondaryColor'],
      plan: SubscriptionPlan.values.firstWhere(
        (plan) => plan.toString() == map['plan'],
        orElse: () => SubscriptionPlan.free,
      ),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      maxCaregivers: map['maxCaregivers'] ?? 10,
      currentCaregivers: map['currentCaregivers'] ?? 0,
      billingInfo: map['billingInfo'] != null
          ? BillingInfo.fromMap(map['billingInfo'])
          : null,
      isActive: map['isActive'] ?? true,
    );
  }

  /// Convert Company to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'logoUrl': logoUrl,
      'primaryColor': primaryColor,
      'secondaryColor': secondaryColor,
      'plan': plan.toString(),
      'createdAt': createdAt,
      'maxCaregivers': maxCaregivers,
      'currentCaregivers': currentCaregivers,
      'billingInfo': billingInfo?.toMap(),
      'isActive': isActive,
    };
  }

  /// Check if company has reached caregiver limit
  bool get hasCapacity {
    return currentCaregivers < maxCaregivers;
  }

  /// Get available caregiver slots
  int get availableSlots {
    return maxCaregivers - currentCaregivers;
  }
}

/// Subscription plans for companies
enum SubscriptionPlan {
  free,
  basic,
  premium,
  enterprise,
}

/// Extension to get plan details
extension SubscriptionPlanExtension on SubscriptionPlan {
  String get name {
    switch (this) {
      case SubscriptionPlan.free:
        return 'Free';
      case SubscriptionPlan.basic:
        return 'Basic';
      case SubscriptionPlan.premium:
        return 'Premium';
      case SubscriptionPlan.enterprise:
        return 'Enterprise';
    }
  }

  int get maxCaregivers {
    switch (this) {
      case SubscriptionPlan.free:
        return 5;
      case SubscriptionPlan.basic:
        return 25;
      case SubscriptionPlan.premium:
        return 100;
      case SubscriptionPlan.enterprise:
        return 999;
    }
  }

  double get monthlyPrice {
    switch (this) {
      case SubscriptionPlan.free:
        return 0.0;
      case SubscriptionPlan.basic:
        return 49.0;
      case SubscriptionPlan.premium:
        return 199.0;
      case SubscriptionPlan.enterprise:
        return 499.0;
    }
  }

  String get description {
    switch (this) {
      case SubscriptionPlan.free:
        return 'Basic features for small teams';
      case SubscriptionPlan.basic:
        return 'Essential features for growing teams';
      case SubscriptionPlan.premium:
        return 'Advanced features for large organizations';
      case SubscriptionPlan.enterprise:
        return 'Custom solutions for enterprise needs';
    }
  }
}

/// Billing information for companies
class BillingInfo {
  final String? stripeCustomerId;
  final String? stripeSubscriptionId;
  final DateTime? subscriptionEndDate;
  final PaymentStatus paymentStatus;
  final String? lastPaymentMethod;
  final DateTime? lastPaymentDate;
  final double? lastPaymentAmount;

  BillingInfo({
    this.stripeCustomerId,
    this.stripeSubscriptionId,
    this.subscriptionEndDate,
    required this.paymentStatus,
    this.lastPaymentMethod,
    this.lastPaymentDate,
    this.lastPaymentAmount,
  });

  /// Factory constructor to create BillingInfo from Map
  factory BillingInfo.fromMap(Map<String, dynamic> map) {
    return BillingInfo(
      stripeCustomerId: map['stripeCustomerId'],
      stripeSubscriptionId: map['stripeSubscriptionId'],
      subscriptionEndDate: map['subscriptionEndDate'] != null
          ? (map['subscriptionEndDate'] as Timestamp).toDate()
          : null,
      paymentStatus: PaymentStatus.values.firstWhere(
        (status) => status.toString() == map['paymentStatus'],
        orElse: () => PaymentStatus.active,
      ),
      lastPaymentMethod: map['lastPaymentMethod'],
      lastPaymentDate: map['lastPaymentDate'] != null
          ? (map['lastPaymentDate'] as Timestamp).toDate()
          : null,
      lastPaymentAmount: map['lastPaymentAmount'],
    );
  }

  /// Convert BillingInfo to Map
  Map<String, dynamic> toMap() {
    return {
      'stripeCustomerId': stripeCustomerId,
      'stripeSubscriptionId': stripeSubscriptionId,
      'subscriptionEndDate': subscriptionEndDate,
      'paymentStatus': paymentStatus.toString(),
      'lastPaymentMethod': lastPaymentMethod,
      'lastPaymentDate': lastPaymentDate,
      'lastPaymentAmount': lastPaymentAmount,
    };
  }
}

/// Payment status enum
enum PaymentStatus {
  active,
  past_due,
  canceled,
  suspended,
}

/// Extension to get payment status display name
extension PaymentStatusExtension on PaymentStatus {
  String get displayName {
    switch (this) {
      case PaymentStatus.active:
        return 'Active';
      case PaymentStatus.past_due:
        return 'Past Due';
      case PaymentStatus.canceled:
        return 'Canceled';
      case PaymentStatus.suspended:
        return 'Suspended';
    }
  }
}