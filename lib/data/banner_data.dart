import 'package:flutter/material.dart';

import '../models/campaign_banner.dart';

/// Ana sayfadaki kampanya banner'ında dönen slaytlar.
const List<CampaignBanner> kCampaignBanners = [
  CampaignBanner(
    title: 'Kış İndirimi',
    subtitle: 'Seçili ürünlerde %30\'a varan indirim',
    icon: Icons.local_offer_rounded,
    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
  ),
  CampaignBanner(
    title: 'Ücretsiz Kargo',
    subtitle: '1.000 ₺ ve üzeri tüm siparişlerde',
    icon: Icons.local_shipping_rounded,
    colors: [Color(0xFF0EA5E9), Color(0xFF14B8A6)],
  ),
  CampaignBanner(
    title: 'Yeni Sezon',
    subtitle: 'Giyim kategorisinde yeni ürünler geldi',
    icon: Icons.auto_awesome_rounded,
    colors: [Color(0xFFF97316), Color(0xFFE11D48)],
  ),
];
