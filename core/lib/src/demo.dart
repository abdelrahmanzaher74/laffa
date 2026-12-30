import 'catalog.dart';

/// A made-up company, so anyone can try everything with no office and no server.
///
/// The phone numbers start with 014, which no Egyptian mobile network uses, so
/// nobody real gets a call.
class DemoCompany {
  DemoCompany({required this._arabic});

  final bool _arabic;

  String _t(String ar, String en) => _arabic ? ar : en;

  Company get company =>
      Company(name: _t('النيل لتوزيع المواد الغذائية', 'Nile Food Distribution'), phone: '01400000000');

  Rep get rep => Rep(id: 'demo-rep', name: _t('كريم', 'Karim'), discountLimit: 500);

  /// A second rep, for the office demo.
  Rep get secondRep => Rep(id: 'demo-rep-2', name: _t('مينا', 'Mina'), discountLimit: 300);

  late final List<Product> products = [
    _product(1, _t('شاي ناعم 40 جم', 'Loose tea 40 g'), 48, 1250, 57600),
    _product(2, _t('سكر 1 كجم', 'Sugar 1 kg'), 10, 3600, 35000),
    _product(3, _t('زيت خليط 700 مل', 'Mixed oil 700 ml'), 12, 6275, 73800),
    _product(4, _t('مكرونة قلم 400 جم', 'Penne pasta 400 g'), 20, 1650, 31800),
    _product(5, _t('صلصة طماطم 300 جم', 'Tomato paste 300 g'), 24, 1875, 43200),
    _product(6, _t('بسكويت سادة', 'Plain biscuits'), 24, 475, 10800),
    _product(7, _t('ويفر شوكولاتة', 'Chocolate wafer'), 36, 725, 24500),
    _product(8, _t('عصير مانجو 235 مل', 'Mango juice 235 ml'), 27, 1000, 25500),
    _product(9, _t('مياه 1.5 لتر', 'Water 1.5 L'), 12, 850, 9600),
    _product(10, _t('جبنة بيضا 1 كجم (بالواحدة)', 'White cheese 1 kg (single)'), 1, 9500, 9500),
  ];

  Product _product(int n, String name, int perCarton, int piece, int carton) =>
      Product(id: 'demo-p$n', name: name, perCarton: perCarton, piecePrice: piece, cartonPrice: carton);

  static const _everyDay = 127;

  late final List<Customer> customers = [
    _customer(1, _t('سوبر ماركت النور', 'El Nour Supermarket'), _t('14 شارع الجمهورية', '14 El Gomhoreya St'), 184050, 500000),
    _customer(2, _t('بقالة الحاج سيد', 'Hag Sayed Grocery'), _t('3 حارة السوق، جنب الجامع', '3 Market Lane, by the mosque'), 0, 150000),
    _customer(3, _t('كشك أم كريم', 'Om Karim Kiosk'), _t('قدام محطة القطر', 'Opposite the train station'), 22575, 25000),
    _customer(4, _t('ماركت الهدى', 'El Hoda Market'), _t('27 شارع المدارس', '27 El Madares St'), 96500, 100000),
    _customer(5, _t('مخبز وبقالة البركة', 'El Baraka Bakery and Grocery'), _t('8 ميدان المحطة', '8 Station Square'), 0, 0),
    _customer(6, _t('سوبر ماركت المدينة', 'City Supermarket'), _t('51 شارع النيل', '51 Nile St'), 412000, 600000),
    _customer(7, _t('بقالة الأمل', 'El Amal Grocery'), _t('19 شارع الورشة', '19 Workshop St'), 38000, 200000),
    _customer(8, _t('مني ماركت السلام', 'El Salam Mini Market'), _t('2 مساكن السلام', '2 El Salam Housing'), 61025, 150000, 0),
    _customer(9, _t('كافتيريا الشباب', 'El Shabab Cafeteria'), _t('جوه مركز الشباب', 'Inside the youth centre'), 0, 100000, 0),
  ];

  Customer _customer(int n, String name, String address, int balance, int limit, [int days = _everyDay]) => Customer(
    id: 'demo-c$n',
    name: name,
    address: address,
    phone: '0140000000$n',
    balance: balance,
    creditLimit: limit,
    days: days,
    position: n,
  );

  /// What the van starts with, in cartons and pieces.
  late final Map<String, int> load = {
    'demo-p1': 2 * 48,
    'demo-p2': 8 * 10,
    'demo-p3': 5 * 12,
    'demo-p4': 6 * 20,
    'demo-p5': 3 * 24 + 6,
    'demo-p6': 10 * 24,
    'demo-p7': 4 * 36,
    'demo-p8': 6 * 27,
    'demo-p9': 15 * 12,
    'demo-p10': 9,
  };
}
