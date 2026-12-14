import '../domain/gov_service.dart';
import '../domain/search_text.dart';
import '../domain/service_repository.dart';

/// In-memory catalog with realistic Egyptian services.
///
/// Simulates latency so loading states are real. Behind the same interface,
/// a remote implementation can replace this without touching the UI.
class FakeServiceRepository implements ServiceRepository {
  FakeServiceRepository({this.latency = const Duration(milliseconds: 300)});

  final Duration latency;

  static const List<GovService> _services = [
    GovService(
      id: 'passport-renewal',
      category: 'civil-status',
      nameAr: 'تجديد جواز السفر',
      nameEn: 'Passport renewal',
      descriptionAr:
          'تجديد جواز السفر المصري لمدة سبع سنوات، مع استلامه من مكتب الجوازات أو بالبريد.',
      descriptionEn:
          'Renew an Egyptian passport for seven years, with pickup at the passport office or delivery by mail.',
      feeMinor: 500000,
      processingDays: 7,
      requiredDocumentsAr: [
        'جواز السفر الحالي',
        'بطاقة الرقم القومي',
        '٤ صور شخصية حديثة',
        'صحيفة الحالة الجنائية',
      ],
      requiredDocumentsEn: [
        'Current passport',
        'National ID card',
        '4 recent photos',
        'Criminal record certificate',
      ],
    ),
    GovService(
      id: 'national-id',
      category: 'civil-status',
      nameAr: 'إصدار بطاقة الرقم القومي',
      nameEn: 'National ID issuance',
      descriptionAr:
          'إصدار أو تجديد بطاقة الرقم القومي من السجل المدني، بما في ذلك تغيير البيانات.',
      descriptionEn:
          'Issue or renew the national ID card at the civil registry, including data changes.',
      feeMinor: 4500,
      processingDays: 14,
      requiredDocumentsAr: ['استمارة بطاقة الرقم القومي', 'إثبات محل الإقامة'],
      requiredDocumentsEn: ['ID application form', 'Proof of residence'],
    ),
    GovService(
      id: 'birth-certificate',
      category: 'civil-status',
      nameAr: 'استخراج شهادة ميلاد',
      nameEn: 'Birth certificate',
      descriptionAr: 'استخراج قيد ميلاد كمبيوتر جديد أو بدل فاقد.',
      descriptionEn:
          'Issue a new computerized birth certificate or a replacement.',
      feeMinor: 5000,
      processingDays: 3,
      requiredDocumentsAr: ['إثبات هوية مقدم الطلب', 'رقم القيد إن وجد'],
      requiredDocumentsEn: ['Applicant ID', 'Registration number if known'],
    ),
    GovService(
      id: 'driving-license',
      category: 'traffic',
      nameAr: 'رخصة قيادة جديدة',
      nameEn: 'New driving license',
      descriptionAr:
          'إصدار رخصة قيادة خاصة بعد اجتياز الاختبار النظري والعملي.',
      descriptionEn:
          'Issue a private driving license after passing the theory and practical tests.',
      feeMinor: 35000,
      processingDays: 10,
      requiredDocumentsAr: [
        'بطاقة الرقم القومي',
        '٤ صور شخصية',
        'شهادة طبية',
        'إثبات مؤهل دراسي أو محو أمية',
      ],
      requiredDocumentsEn: [
        'National ID card',
        '4 photos',
        'Medical certificate',
        'Education or literacy certificate',
      ],
    ),
    GovService(
      id: 'property-registration',
      category: 'real-estate',
      nameAr: 'تسجيل عقار',
      nameEn: 'Property registration',
      descriptionAr: 'تسجيل عقد ملكية عقار في الشهر العقاري.',
      descriptionEn:
          'Register a property ownership contract at the real estate registry.',
      feeMinor: 200000,
      processingDays: 30,
      requiredDocumentsAr: [
        'العقد الابتدائي',
        'بطاقة الرقم القومي للطرفين',
        'شهادة تصرفات عقارية',
      ],
      requiredDocumentsEn: [
        'Preliminary contract',
        'National IDs of both parties',
        'Real estate transactions certificate',
      ],
    ),
    GovService(
      id: 'health-insurance-card',
      category: 'health',
      nameAr: 'بطاقة التأمين الصحي الشامل',
      nameEn: 'Universal health insurance card',
      descriptionAr: 'التسجيل في منظومة التأمين الصحي الشامل وإصدار البطاقة.',
      descriptionEn:
          'Register in the universal health insurance system and issue the card.',
      feeMinor: 0,
      processingDays: 21,
      requiredDocumentsAr: ['بطاقة الرقم القومي', 'شهادة الميلاد'],
      requiredDocumentsEn: ['National ID card', 'Birth certificate'],
    ),
    GovService(
      id: 'commercial-registry',
      category: 'business',
      nameAr: 'قيد في السجل التجاري',
      nameEn: 'Commercial registry entry',
      descriptionAr: 'قيد منشأة فردية أو شركة في السجل التجاري.',
      descriptionEn:
          'Register a sole proprietorship or company in the commercial registry.',
      feeMinor: 12000,
      processingDays: 5,
      requiredDocumentsAr: [
        'عقد إيجار أو ملكية مقر النشاط',
        'بطاقة الرقم القومي',
        'البطاقة الضريبية',
      ],
      requiredDocumentsEn: [
        'Lease or ownership contract for the premises',
        'National ID card',
        'Tax card',
      ],
    ),
    GovService(
      id: 'pension-inquiry',
      category: 'social',
      nameAr: 'الاستعلام عن المعاش',
      nameEn: 'Pension inquiry',
      descriptionAr: 'الاستعلام عن قيمة المعاش ومواعيد الصرف.',
      descriptionEn: 'Check pension amount and disbursement dates.',
      feeMinor: 0,
      processingDays: 0,
      requiredDocumentsAr: ['الرقم التأميني'],
      requiredDocumentsEn: ['Insurance number'],
    ),
  ];

  @override
  Future<List<GovService>> listServices() async {
    await Future<void>.delayed(latency);
    return List.unmodifiable(_services);
  }

  @override
  Future<List<GovService>> search(String query) async {
    // Both sides are folded, so "احوال" finds "الأحوال" and "تامين" finds
    // "التأمين": the spelling a citizen types is rarely the spelling the
    // content uses.
    final needle = normalizeForSearch(query);
    final all = await listServices();
    if (needle.isEmpty) return all;
    return all
        .where(
          (service) =>
              normalizeForSearch(service.nameAr).contains(needle) ||
              normalizeForSearch(service.nameEn).contains(needle),
        )
        .toList(growable: false);
  }
}
