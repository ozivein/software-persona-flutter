import 'package:flutter/material.dart';

/// Ana sayfanın üstündeki kampanya banner'ında gösterilen bir slayt.
class CampaignBanner {
  const CampaignBanner({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  /// Arka plan gradyanının renkleri (soldan sağa).
  final List<Color> colors;
}
