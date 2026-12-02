import 'dart:ui';

/// A government service a citizen can start from the app.
///
/// Names, descriptions and document lists are stored per language instead
/// of going through the string catalog: this is data, and real deployments
/// would receive it from a content API. The UI picks a column by locale.
final class GovService {
  const GovService({
    required this.id,
    required this.category,
    required this.nameAr,
    required this.nameEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.feeMinor,
    required this.processingDays,
    required this.requiredDocumentsAr,
    required this.requiredDocumentsEn,
  });

  final String id;
  final String category;

  final String nameAr;
  final String nameEn;
  final String descriptionAr;
  final String descriptionEn;

  /// Fee in piasters (EGP minor units); zero means free of charge.
  final int feeMinor;

  /// Typical end-to-end processing time in days; zero means same day.
  final int processingDays;

  final List<String> requiredDocumentsAr;
  final List<String> requiredDocumentsEn;

  String localizedName(Locale locale) =>
      locale.languageCode == 'ar' ? nameAr : nameEn;

  String localizedDescription(Locale locale) =>
      locale.languageCode == 'ar' ? descriptionAr : descriptionEn;

  List<String> localizedDocuments(Locale locale) =>
      locale.languageCode == 'ar' ? requiredDocumentsAr : requiredDocumentsEn;
}
