// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'words.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class WordsEn extends Words {
  WordsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Laffa';

  @override
  String get welcomeLine =>
      'Selling, collecting and counting the van, with no internet.';

  @override
  String get tryDemo => 'Try it with a demo company';

  @override
  String get tryDemoHint => 'Everything works, with no account and no server.';

  @override
  String get haveCode => 'I have a code from the office';

  @override
  String get otherLanguage => 'عربي';

  @override
  String get signInTitle => 'Sign in with the office\'s code';

  @override
  String get officeAddress => 'Office address';

  @override
  String get officeAddressHint => 'For example 192.168.1.20:8080';

  @override
  String get officeCode => 'Code (8 digits)';

  @override
  String get signIn => 'Sign in';

  @override
  String get signInOnce =>
      'You need a connection only now. After this, everything works without one.';

  @override
  String get badAddress =>
      'This address will not work. Use one that starts with https, or a computer on the same network.';

  @override
  String get badCode => 'The code has 8 digits.';

  @override
  String get problemNoConnection =>
      'The office cannot be reached. Check the connection and the address.';

  @override
  String get problemTrouble =>
      'Something answered, but it is not the office. Check the address, or whether the Wi-Fi wants you to sign in.';

  @override
  String get problemWrongCode => 'Wrong code. Check it with the office.';

  @override
  String get problemCodeUsed =>
      'This code was used on another phone. Ask for a new one.';

  @override
  String get problemTooMany => 'Too many wrong tries. Wait ten minutes.';

  @override
  String get problemSignedOut =>
      'The office no longer knows this phone. Call the office. Your receipts are safe here.';

  @override
  String get tabRoute => 'Route';

  @override
  String get tabVan => 'Van';

  @override
  String get tabBook => 'Book';

  @override
  String get tabClose => 'Close';

  @override
  String get routeToday => 'Today\'s route';

  @override
  String get allCustomers => 'All customers';

  @override
  String visitedOf(int done, int all) {
    return 'Visited $done of $all';
  }

  @override
  String get next => 'Next';

  @override
  String get owes => 'Owes';

  @override
  String get owesNothing => 'Owes nothing';

  @override
  String get inCredit => 'We owe them';

  @override
  String get search => 'Search by name';

  @override
  String get noRouteToday =>
      'No visits are planned for today. You can sell to anyone under All customers.';

  @override
  String get noCustomers =>
      'No customers yet. The office adds them and they arrive when there is a connection.';

  @override
  String get nothingFound => 'Nothing with this name.';

  @override
  String get routeDone => 'Today\'s route is done.';

  @override
  String get sell => 'Sell';

  @override
  String get collect => 'Collect';

  @override
  String get takeBack => 'Return';

  @override
  String get map => 'Map';

  @override
  String get call => 'Call';

  @override
  String get noApp => 'No app on this phone can open this.';

  @override
  String get creditLimit => 'Credit limit';

  @override
  String get cashOnly => 'Cash only';

  @override
  String get noLimit => 'No limit';

  @override
  String get receiptsHere => 'Receipts on this phone';

  @override
  String get noReceipts => 'No receipts yet.';

  @override
  String get carton => 'Carton';

  @override
  String get piece => 'Piece';

  @override
  String left(String quantity) {
    return '$quantity left';
  }

  @override
  String get noneLeft => 'None left in the van';

  @override
  String perCarton(int count) {
    return '$count in a carton';
  }

  @override
  String add(String name) {
    return 'Add $name';
  }

  @override
  String remove(String name) {
    return 'Take off $name';
  }

  @override
  String howMany(String unit) {
    return 'How many? ($unit)';
  }

  @override
  String atMost(String most) {
    return 'The van has $most';
  }

  @override
  String get continueButton => 'Continue';

  @override
  String get total => 'Total';

  @override
  String get emptyVan =>
      'The van is empty. The office loads it, and that arrives with a connection.';

  @override
  String get checkout => 'Check and save';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get discount => 'Discount';

  @override
  String get noDiscount => 'No discount';

  @override
  String discountMost(String amount) {
    return 'The most you may take off here is $amount pounds';
  }

  @override
  String get paidNow => 'What do they pay now?';

  @override
  String get allCash => 'All cash';

  @override
  String get allCredit => 'On account';

  @override
  String get partCash => 'Part cash';

  @override
  String get paidCash => 'Paid in cash';

  @override
  String get restOnAccount => 'Added to the balance';

  @override
  String overCredit(String amount) {
    return 'This passes the credit limit by $amount pounds.';
  }

  @override
  String get overCreditHint => 'You can go on. The office will see it.';

  @override
  String get save => 'Save the receipt';

  @override
  String get saveAnyway => 'Save anyway';

  @override
  String sellPageTitle(String name) {
    return 'Sell to $name';
  }

  @override
  String returnPageTitle(String name) {
    return 'Return from $name';
  }

  @override
  String get good => 'Good';

  @override
  String get damaged => 'Damaged';

  @override
  String get goodHint => 'Goes back on sale';

  @override
  String get deduction => 'Taken off the value';

  @override
  String get returnValue => 'Value';

  @override
  String get refundHow => 'How do they get the money?';

  @override
  String get offBalance => 'Off the balance';

  @override
  String get refundCash => 'All in cash';

  @override
  String get refundPart => 'Part cash';

  @override
  String get refunded => 'Refunded in cash';

  @override
  String notEnoughCash(String amount) {
    return 'You hold only $amount pounds.';
  }

  @override
  String collectTitle(String name) {
    return 'Collect from $name';
  }

  @override
  String get amount => 'Amount';

  @override
  String get wholeBalance => 'The whole balance';

  @override
  String moreThanOwed(String amount) {
    return 'This is more than they owe. They will be $amount pounds in credit.';
  }

  @override
  String get saveCollection => 'I have the cash';

  @override
  String get notSavedRules =>
      'Not saved: the stock or the balance changed. Check the numbers.';

  @override
  String get receiptSale => 'Sales receipt';

  @override
  String get receiptReturn => 'Return receipt';

  @override
  String get receiptCollection => 'Cash receipt';

  @override
  String get receiptClose => 'Day close';

  @override
  String get date => 'Date';

  @override
  String get customer => 'Customer';

  @override
  String get rep => 'Rep';

  @override
  String get item => 'Item';

  @override
  String get quantity => 'Quantity';

  @override
  String get balanceAfter => 'Balance after this receipt';

  @override
  String receivedFrom(String name) {
    return 'Received from $name';
  }

  @override
  String get notTax => 'This is not a tax invoice';

  @override
  String get share => 'Send receipt';

  @override
  String get shareReport => 'Send the report';

  @override
  String shareText(String kind, String number, String company) {
    return '$kind $number, $company';
  }

  @override
  String get done => 'Done';

  @override
  String get saved => 'Saved on this phone';

  @override
  String get allArrived => 'The office has everything';

  @override
  String get arrivedMark => 'The office has it';

  @override
  String allArrivedAt(String time) {
    return 'The office has everything · $time';
  }

  @override
  String get nothingYet => 'No receipts yet';

  @override
  String get willSend => 'They go by themselves when there is a connection.';

  @override
  String get sending => 'Sending now…';

  @override
  String get sendNow => 'Send now';

  @override
  String get refusedNote =>
      'The office did not take some receipts. Call them with the marked numbers.';

  @override
  String get refusedMark => 'Not taken by the office';

  @override
  String get waitingMark => 'Not sent yet';

  @override
  String get tryAgain => 'Try again';

  @override
  String lastSent(String time) {
    return 'Last reached the office: $time';
  }

  @override
  String get neverSent => 'This phone has not reached the office yet.';

  @override
  String get practiceNetwork => 'Practice connection';

  @override
  String get practiceOff =>
      'Off: as if the phone had no internet. Receipts wait here.';

  @override
  String get practiceOn =>
      'On: receipts reach a pretend office inside the app.';

  @override
  String get bookTitle => 'Receipt book';

  @override
  String bookNumber(int number) {
    return 'Book number $number';
  }

  @override
  String get today => 'Today';

  @override
  String get sinceClose => 'Since the last closing';

  @override
  String get before => 'Earlier';

  @override
  String get vanTitle => 'In the van';

  @override
  String get vanEmpty => 'There are no goods in the van.';

  @override
  String get loadedToday => 'Loaded today';

  @override
  String get damagedInVan => 'Damaged, going back';

  @override
  String get closeTitle => 'Close the day';

  @override
  String openSince(String time) {
    return 'Since $time';
  }

  @override
  String get cashExpected => 'Cash you should have';

  @override
  String get cashSales => 'Cash sales';

  @override
  String get collections => 'Collections';

  @override
  String get refunds => 'Refunds';

  @override
  String get openingCash => 'Carried over from the old phone';

  @override
  String get goodsExpected => 'Goods that should be left';

  @override
  String get opening => 'Opening';

  @override
  String get loaded => 'Loaded';

  @override
  String get sold => 'Sold';

  @override
  String get returned => 'Returned';

  @override
  String get shouldBe => 'Expected';

  @override
  String get startCount => 'Start counting';

  @override
  String get countTitle => 'Count goods and cash';

  @override
  String get matches => 'Matches';

  @override
  String get typeCount => 'Type the count';

  @override
  String countOf(String name) {
    return 'Count of $name';
  }

  @override
  String get cashInHand => 'Cash in your hand';

  @override
  String get countCash => 'Count the cash';

  @override
  String toCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things left to count',
      one: '1 thing left to count',
    );
    return '$_temp0';
  }

  @override
  String get closeNow => 'Close the day';

  @override
  String get closeQuestion => 'Close the day?';

  @override
  String get closeAllMatch =>
      'Everything matches. A new day starts with the goods you counted.';

  @override
  String closeDifferences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count counts are different',
      one: '1 count is different',
    );
    return '$_temp0. The office will see it.';
  }

  @override
  String get back => 'Back';

  @override
  String get dayChanged =>
      'Goods arrived or a receipt was written while you counted. Count again from the start.';

  @override
  String get nothingToClose => 'Nothing happened since the last closing.';

  @override
  String get counted => 'Counted';

  @override
  String get difference => 'Difference';

  @override
  String get noDifference => 'No difference';

  @override
  String short(String quantity) {
    return '$quantity short';
  }

  @override
  String over(String quantity) {
    return '$quantity over';
  }

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get company => 'Company';

  @override
  String get companyPhone => 'Company phone';

  @override
  String get discountLimit => 'Your discount limit';

  @override
  String get leaveDemo => 'Leave the demo';

  @override
  String get leaveDemoHint => 'This erases the demo receipts from this phone.';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutHint =>
      'Receipts that arrived stay with the office. Signing in again needs a new code.';

  @override
  String get signOutBlocked =>
      'Some receipts have not reached the office. Send them first, then sign out.';

  @override
  String get licences => 'Font and library licences';

  @override
  String get demoBadge => 'Demo';

  @override
  String get pounds => 'pounds';

  @override
  String get close => 'Close';

  @override
  String get clear => 'Clear';

  @override
  String get ok => 'OK';

  @override
  String get pagePhone => 'Phone';

  @override
  String get address => 'Address';

  @override
  String cartons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartons',
      one: '1 carton',
    );
    return '$_temp0';
  }

  @override
  String pieces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces',
      one: '1 piece',
    );
    return '$_temp0';
  }

  @override
  String unsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count receipts not sent yet',
      one: '1 receipt not sent yet',
    );
    return '$_temp0';
  }
}
