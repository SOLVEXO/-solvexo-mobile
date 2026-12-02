import 'package:book_store_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';

/// Static metadata for the 6 AI Studio tools — drives the hub grid, history
/// filter chips, and generic label/icon lookups. `toolType` matches the
/// backend's `AiToolType` string exactly.
class AiToolMeta {
  final String toolType;
  final String title;
  final String description;
  final IconData icon;

  /// Short name for the history filter chips.
  final String shortTitle;
  final String route;

  const AiToolMeta({
    required this.toolType,
    required this.title,
    required this.description,
    required this.icon,
    required this.shortTitle,
    required this.route,
  });

  static const listingWriter = AiToolMeta(
    toolType: 'listing_writer',
    title: 'Listing Writer',
    description: 'Generate a product title, description & tags',
    icon: Icons.edit_note_rounded,
    shortTitle: 'Listing',
    route: Routes.aiStudioListingWriter,
  );

  static const seoBooster = AiToolMeta(
    toolType: 'seo_booster',
    title: 'SEO Booster',
    description: 'Optimize tags & titles for search ranking',
    icon: Icons.trending_up_rounded,
    shortTitle: 'SEO',
    route: Routes.aiStudioSeoBooster,
  );

  static const emailCampaigns = AiToolMeta(
    toolType: 'email_campaigns',
    title: 'Email Campaigns',
    description: 'Draft buyer-facing marketing emails',
    icon: Icons.mail_outline_rounded,
    shortTitle: 'Email',
    route: Routes.aiStudioEmailCampaigns,
  );

  static const worksheetBuilder = AiToolMeta(
    toolType: 'worksheet_builder',
    title: 'Worksheet Builder',
    description: 'Build worksheet questions & an answer key',
    icon: Icons.description_outlined,
    shortTitle: 'Worksheet',
    route: Routes.aiStudioWorksheetBuilder,
  );

  static const priceOptimizer = AiToolMeta(
    toolType: 'price_optimizer',
    title: 'Price Optimizer',
    description: 'Data-backed pricing from comparable listings',
    icon: Icons.sell_outlined,
    shortTitle: 'Price',
    route: Routes.aiStudioPriceOptimizer,
  );

  static const imageEnhancer = AiToolMeta(
    toolType: 'image_enhancer',
    title: 'Image Enhancer',
    description: 'Upscale, denoise, or clean up a product photo',
    icon: Icons.photo_camera_outlined,
    shortTitle: 'Image',
    route: Routes.aiStudioImageEnhancer,
  );

  static const all = <AiToolMeta>[
    listingWriter,
    seoBooster,
    emailCampaigns,
    worksheetBuilder,
    priceOptimizer,
    imageEnhancer,
  ];

  static AiToolMeta byToolType(String toolType) =>
      all.firstWhere((t) => t.toolType == toolType, orElse: () => listingWriter);
}
