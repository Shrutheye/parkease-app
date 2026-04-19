import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Status of a parking spot.
enum SpotStatus {
  available('available'),
  occupied('occupied'),
  maintenance('maintenance');

  const SpotStatus(this.value);
  final String value;

  static SpotStatus fromString(String value) {
    return SpotStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => SpotStatus.available,
    );
  }

  String get displayName {
    switch (this) {
      case SpotStatus.available:
        return 'Available';
      case SpotStatus.occupied:
        return 'Occupied';
      case SpotStatus.maintenance:
        return 'Under Maintenance';
    }
  }

  Color get color {
    switch (this) {
      case SpotStatus.available:
        return AppColors.available;
      case SpotStatus.occupied:
        return AppColors.occupied;
      case SpotStatus.maintenance:
        return AppColors.maintenance;
    }
  }

  IconData get icon {
    switch (this) {
      case SpotStatus.available:
        return Icons.check_circle;
      case SpotStatus.occupied:
        return Icons.block;
      case SpotStatus.maintenance:
        return Icons.build_circle;
    }
  }
}

/// Type of parking spot.
enum SpotType {
  covered('covered'),
  uncovered('uncovered'),
  garage('garage'),
  evCharging('ev_charging');

  const SpotType(this.value);
  final String value;

  static SpotType fromString(String value) {
    return SpotType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => SpotType.uncovered,
    );
  }

  String get displayName {
    switch (this) {
      case SpotType.covered:
        return 'Covered';
      case SpotType.uncovered:
        return 'Uncovered';
      case SpotType.garage:
        return 'Garage';
      case SpotType.evCharging:
        return 'EV Charging';
    }
  }

  IconData get icon {
    switch (this) {
      case SpotType.covered:
        return Icons.roofing;
      case SpotType.uncovered:
        return Icons.wb_sunny;
      case SpotType.garage:
        return Icons.garage;
      case SpotType.evCharging:
        return Icons.ev_station;
    }
  }
}
