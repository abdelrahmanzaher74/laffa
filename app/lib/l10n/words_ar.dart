// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'words.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class WordsAr extends Words {
  WordsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'لفّة';

  @override
  String get welcomeLine => 'بيع وتحصيل وجرد العربية، من غير نت.';

  @override
  String get tryDemo => 'جرّب بشركة تجريبية';

  @override
  String get tryDemoHint => 'كل حاجة شغالة، من غير تسجيل ومن غير سيرفر.';

  @override
  String get haveCode => 'معايا كود من المكتب';

  @override
  String get otherLanguage => 'English';

  @override
  String get signInTitle => 'دخول بكود المكتب';

  @override
  String get officeAddress => 'عنوان المكتب';

  @override
  String get officeAddressHint => 'مثلاً 192.168.1.20:8080';

  @override
  String get officeCode => 'الكود (8 أرقام)';

  @override
  String get signIn => 'دخول';

  @override
  String get signInOnce => 'محتاج نت دلوقتي بس. بعد كده الشغل كله من غير نت.';

  @override
  String get badAddress =>
      'العنوان ده مش مظبوط. اكتب عنوان يبدأ بـ https، أو عنوان جهاز على نفس الشبكة.';

  @override
  String get badCode => 'الكود 8 أرقام.';

  @override
  String get problemNoConnection =>
      'مش عارفين نوصل للمكتب. اتأكد من النت والعنوان.';

  @override
  String get problemTrouble =>
      'فيه رد، بس مش من برنامج المكتب. اتأكد من العنوان، أو إن الواي فاي مش طالب تسجيل دخول.';

  @override
  String get problemWrongCode => 'الكود غلط. اتأكد منه مع المكتب.';

  @override
  String get problemCodeUsed =>
      'الكود ده اتستخدم على موبايل تاني. اطلب كود جديد.';

  @override
  String get problemTooMany => 'محاولات كتير غلط. استنى عشر دقايق.';

  @override
  String get problemSignedOut =>
      'المكتب ما بقاش يعرف الموبايل ده. كلّم المكتب. ورقك محفوظ هنا.';

  @override
  String get tabRoute => 'الخط';

  @override
  String get tabVan => 'العربية';

  @override
  String get tabBook => 'الدفتر';

  @override
  String get tabClose => 'التقفيل';

  @override
  String get routeToday => 'خط النهارده';

  @override
  String get allCustomers => 'كل العملاء';

  @override
  String visitedOf(int done, int all) {
    return 'زرت $done من $all';
  }

  @override
  String get next => 'الجاي';

  @override
  String get owes => 'عليه';

  @override
  String get owesNothing => 'مفيش عليه حاجة';

  @override
  String get inCredit => 'ليه عندنا';

  @override
  String get search => 'دوّر بالاسم';

  @override
  String get noRouteToday =>
      'مفيش زيارات متسجلة للنهارده. تقدر تبيع لأي حد من «كل العملاء».';

  @override
  String get noCustomers =>
      'لسه مفيش عملاء. المكتب بيضيفهم وبيوصلوا هنا مع النت.';

  @override
  String get nothingFound => 'مفيش حد بالاسم ده.';

  @override
  String get routeDone => 'خلصت خط النهارده.';

  @override
  String get sell => 'بيع';

  @override
  String get collect => 'تحصيل';

  @override
  String get takeBack => 'مرتجع';

  @override
  String get map => 'الخريطة';

  @override
  String get call => 'اتصال';

  @override
  String get noApp => 'مفيش تطبيق على الموبايل يفتح ده.';

  @override
  String get creditLimit => 'حد الائتمان';

  @override
  String get cashOnly => 'كاش بس';

  @override
  String get noLimit => 'من غير حد';

  @override
  String get receiptsHere => 'ورقه على الموبايل ده';

  @override
  String get noReceipts => 'لسه مفيش ورق.';

  @override
  String get carton => 'كرتونة';

  @override
  String get piece => 'قطعة';

  @override
  String left(String quantity) {
    return 'فاضل $quantity';
  }

  @override
  String get noneLeft => 'خلص من العربية';

  @override
  String perCarton(int count) {
    return 'الكرتونة $count قطعة';
  }

  @override
  String add(String name) {
    return 'زوّد $name';
  }

  @override
  String remove(String name) {
    return 'شيل من $name';
  }

  @override
  String howMany(String unit) {
    return 'كام $unit؟';
  }

  @override
  String atMost(String most) {
    return 'الموجود $most';
  }

  @override
  String get continueButton => 'كمّل';

  @override
  String get total => 'الإجمالي';

  @override
  String get emptyVan =>
      'العربية فاضية. التحميل بييجي من المكتب لما يبقى فيه نت.';

  @override
  String get checkout => 'راجع واحفظ';

  @override
  String get subtotal => 'المجموع';

  @override
  String get discount => 'خصم';

  @override
  String get noDiscount => 'من غير خصم';

  @override
  String discountMost(String amount) {
    return 'أكبر خصم ليك هنا $amount جنيه';
  }

  @override
  String get paidNow => 'هيدفع إيه دلوقتي؟';

  @override
  String get allCash => 'كله كاش';

  @override
  String get allCredit => 'على الحساب';

  @override
  String get partCash => 'جزء كاش';

  @override
  String get paidCash => 'مدفوع كاش';

  @override
  String get restOnAccount => 'الباقي على الحساب';

  @override
  String overCredit(String amount) {
    return 'كده هيعدّي حد الائتمان بـ $amount جنيه.';
  }

  @override
  String get overCreditHint => 'تقدر تكمّل، والمكتب هيشوفها.';

  @override
  String get save => 'احفظ الإيصال';

  @override
  String get saveAnyway => 'احفظ برضه';

  @override
  String sellPageTitle(String name) {
    return 'بيع لـ $name';
  }

  @override
  String returnPageTitle(String name) {
    return 'مرتجع من $name';
  }

  @override
  String get good => 'سليم';

  @override
  String get damaged => 'تالف';

  @override
  String get goodHint => 'بيرجع للبيع';

  @override
  String get deduction => 'يتخصم من قيمته';

  @override
  String get returnValue => 'قيمة المرتجع';

  @override
  String get refundHow => 'هياخد فلوسه إزاي؟';

  @override
  String get offBalance => 'تنزل من حسابه';

  @override
  String get refundCash => 'كاش كله';

  @override
  String get refundPart => 'جزء كاش';

  @override
  String get refunded => 'اتردّ كاش';

  @override
  String notEnoughCash(String amount) {
    return 'معاك $amount جنيه بس.';
  }

  @override
  String collectTitle(String name) {
    return 'تحصيل من $name';
  }

  @override
  String get amount => 'المبلغ';

  @override
  String get wholeBalance => 'الحساب كله';

  @override
  String moreThanOwed(String amount) {
    return 'ده أكتر من اللي عليه. هيبقى ليه $amount جنيه.';
  }

  @override
  String get saveCollection => 'استلمت المبلغ';

  @override
  String get notSavedRules =>
      'ما اتحفظش: المخزون أو الحساب اتغيّر. راجع الأرقام.';

  @override
  String get receiptSale => 'إيصال بيع';

  @override
  String get receiptReturn => 'إيصال مرتجع';

  @override
  String get receiptCollection => 'إيصال تحصيل';

  @override
  String get receiptClose => 'تقفيل يوم';

  @override
  String get date => 'التاريخ';

  @override
  String get customer => 'العميل';

  @override
  String get rep => 'المندوب';

  @override
  String get item => 'الصنف';

  @override
  String get quantity => 'الكمية';

  @override
  String get balanceAfter => 'الحساب بعد الإيصال';

  @override
  String receivedFrom(String name) {
    return 'استلمنا من $name';
  }

  @override
  String get notTax => 'هذا الإيصال ليس فاتورة ضريبية';

  @override
  String get share => 'ابعت للعميل';

  @override
  String get shareReport => 'ابعت التقفيل';

  @override
  String shareText(String kind, String number, String company) {
    return '$kind رقم $number، $company';
  }

  @override
  String get done => 'تم';

  @override
  String get saved => 'اتحفظ على الموبايل';

  @override
  String get allArrived => 'كل الورق وصل المكتب';

  @override
  String get arrivedMark => 'وصلت المكتب';

  @override
  String allArrivedAt(String time) {
    return 'كل الورق وصل المكتب · $time';
  }

  @override
  String get nothingYet => 'لسه مفيش ورق النهارده';

  @override
  String get willSend => 'هتتبعت لوحدها أول ما يبقى فيه نت.';

  @override
  String get sending => 'بنبعت دلوقتي…';

  @override
  String get sendNow => 'ابعت دلوقتي';

  @override
  String get refusedNote =>
      'المكتب ما قبلش ورق. كلّم المكتب بالأرقام اللي عليها علامة.';

  @override
  String get refusedMark => 'المكتب ما قبلهاش';

  @override
  String get waitingMark => 'لسه ما اتبعتتش';

  @override
  String get tryAgain => 'جرّب تاني';

  @override
  String lastSent(String time) {
    return 'آخر مرة وصلنا للمكتب: $time';
  }

  @override
  String get neverSent => 'لسه ما وصلناش للمكتب من الموبايل ده.';

  @override
  String get practiceNetwork => 'نت التجربة';

  @override
  String get practiceOff => 'مقفول: كأن الموبايل من غير نت. الورق بيستنى هنا.';

  @override
  String get practiceOn => 'مفتوح: الورق بيوصل لمكتب تجريبي جوه التطبيق.';

  @override
  String get bookTitle => 'دفتر الإيصالات';

  @override
  String bookNumber(int number) {
    return 'دفتر رقم $number';
  }

  @override
  String get today => 'النهارده';

  @override
  String get sinceClose => 'من آخر تقفيل';

  @override
  String get before => 'قبل كده';

  @override
  String get vanTitle => 'في العربية';

  @override
  String get vanEmpty => 'مفيش بضاعة في العربية.';

  @override
  String get loadedToday => 'تحميل النهارده';

  @override
  String get damagedInVan => 'تالف راجع المكتب';

  @override
  String get closeTitle => 'تقفيل اليوم';

  @override
  String openSince(String time) {
    return 'من $time';
  }

  @override
  String get cashExpected => 'الكاش اللي المفروض معاك';

  @override
  String get cashSales => 'مبيعات كاش';

  @override
  String get collections => 'تحصيل';

  @override
  String get refunds => 'اتردّ للعملاء';

  @override
  String get openingCash => 'كان معاك من الموبايل القديم';

  @override
  String get goodsExpected => 'البضاعة اللي المفروض تبقى';

  @override
  String get opening => 'أول اليوم';

  @override
  String get loaded => 'تحميل';

  @override
  String get sold => 'اتباع';

  @override
  String get returned => 'رجع';

  @override
  String get shouldBe => 'المفروض';

  @override
  String get startCount => 'ابدأ العدّ';

  @override
  String get countTitle => 'عدّ البضاعة والكاش';

  @override
  String get matches => 'مظبوط';

  @override
  String get typeCount => 'اكتب العدد';

  @override
  String countOf(String name) {
    return 'عدد $name';
  }

  @override
  String get cashInHand => 'الكاش اللي معاك';

  @override
  String get countCash => 'عدّ الكاش';

  @override
  String toCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فاضل $count حاجة تتعد',
      few: 'فاضل $count حاجات تتعد',
      two: 'فاضل حاجتين يتعدوا',
      one: 'فاضل حاجة واحدة تتعد',
    );
    return '$_temp0';
  }

  @override
  String get closeNow => 'اقفل اليوم';

  @override
  String get closeQuestion => 'تقفل اليوم؟';

  @override
  String get closeAllMatch =>
      'كله مظبوط. بعد التقفيل بيبدأ يوم جديد بالبضاعة اللي عديتها.';

  @override
  String closeDifferences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فيه فرق في $count حاجة',
      few: 'فيه فرق في $count حاجات',
      two: 'فيه فرق في حاجتين',
      one: 'فيه فرق في حاجة واحدة',
    );
    return '$_temp0. المكتب هيشوف الفرق.';
  }

  @override
  String get back => 'رجوع';

  @override
  String get dayChanged => 'وصل تحميل أو اتكتب ورق وانت بتعد. عد من الأول.';

  @override
  String get nothingToClose => 'مفيش حركة من آخر تقفيل.';

  @override
  String get counted => 'المعدود';

  @override
  String get difference => 'الفرق';

  @override
  String get noDifference => 'مفيش فرق';

  @override
  String short(String quantity) {
    return 'ناقص $quantity';
  }

  @override
  String over(String quantity) {
    return 'زيادة $quantity';
  }

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get company => 'الشركة';

  @override
  String get companyPhone => 'تليفون الشركة';

  @override
  String get discountLimit => 'حد الخصم بتاعك';

  @override
  String get leaveDemo => 'اخرج من التجربة';

  @override
  String get leaveDemoHint => 'بيمسح ورق التجربة من الموبايل.';

  @override
  String get signOut => 'خروج';

  @override
  String get signOutHint =>
      'الورق اللي وصل المكتب بيفضل هناك. الدخول تاني محتاج كود جديد.';

  @override
  String get signOutBlocked =>
      'لسه فيه ورق ما وصلش المكتب. ابعته الأول وبعدين اخرج.';

  @override
  String get licences => 'تراخيص الخطوط والمكتبات';

  @override
  String get demoBadge => 'تجربة';

  @override
  String get pounds => 'جنيه';

  @override
  String get close => 'اقفل';

  @override
  String get clear => 'امسح';

  @override
  String get ok => 'تمام';

  @override
  String get pagePhone => 'تليفون';

  @override
  String get address => 'العنوان';

  @override
  String cartons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count كرتونة',
      few: '$count كراتين',
      two: '$count كرتونة',
    );
    return '$_temp0';
  }

  @override
  String pieces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قطعة',
      few: '$count قطع',
      two: '$count قطعة',
    );
    return '$_temp0';
  }

  @override
  String unsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ورقة لسه ما اتبعتتش',
      few: '$count ورقات لسه ما اتبعتوش',
      two: 'ورقتين لسه ما اتبعتوش',
      one: 'ورقة واحدة لسه ما اتبعتتش',
    );
    return '$_temp0';
  }
}
