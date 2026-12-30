import 'package:laffa_core/laffa_core.dart';

import 'office.dart';

/// The same made-up company that the app has inside, with a second rep.
void fillWithDemo(Office office, {bool arabic = true}) {
  final demo = DemoCompany(arabic: arabic);
  office.saveCompany(demo.company);
  demo.products.forEach(office.saveProduct);
  office.saveRep(demo.rep);
  office.saveRep(demo.secondRep);
  for (final (i, customer) in demo.customers.indexed) {
    office.saveCustomer(customer, repId: i < 7 ? demo.rep.id : demo.secondRep.id);
  }
  office.loadVan(demo.rep.id, demo.load);
}
