import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'words_ar.dart';
import 'words_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Words
/// returned by `Words.of(context)`.
///
/// Applications need to include `Words.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/words.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Words.localizationsDelegates,
///   supportedLocales: Words.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the Words.supportedLocales
/// property.
abstract class Words {
  Words(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Words of(BuildContext context) {
    return Localizations.of<Words>(context, Words)!;
  }

  static const LocalizationsDelegate<Words> delegate = _WordsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Laffa'**
  String get appName;

  /// No description provided for @welcomeLine.
  ///
  /// In en, this message translates to:
  /// **'Selling, collecting and counting the van, with no internet.'**
  String get welcomeLine;

  /// No description provided for @tryDemo.
  ///
  /// In en, this message translates to:
  /// **'Try it with a demo company'**
  String get tryDemo;

  /// No description provided for @tryDemoHint.
  ///
  /// In en, this message translates to:
  /// **'Everything works, with no account and no server.'**
  String get tryDemoHint;

  /// No description provided for @haveCode.
  ///
  /// In en, this message translates to:
  /// **'I have a code from the office'**
  String get haveCode;

  /// No description provided for @otherLanguage.
  ///
  /// In en, this message translates to:
  /// **'عربي'**
  String get otherLanguage;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the office\'s code'**
  String get signInTitle;

  /// No description provided for @officeAddress.
  ///
  /// In en, this message translates to:
  /// **'Office address'**
  String get officeAddress;

  /// No description provided for @officeAddressHint.
  ///
  /// In en, this message translates to:
  /// **'For example 192.168.1.20:8080'**
  String get officeAddressHint;

  /// No description provided for @officeCode.
  ///
  /// In en, this message translates to:
  /// **'Code (8 digits)'**
  String get officeCode;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signInOnce.
  ///
  /// In en, this message translates to:
  /// **'You need a connection only now. After this, everything works without one.'**
  String get signInOnce;

  /// No description provided for @badAddress.
  ///
  /// In en, this message translates to:
  /// **'This address will not work. Use one that starts with https, or a computer on the same network.'**
  String get badAddress;

  /// No description provided for @badCode.
  ///
  /// In en, this message translates to:
  /// **'The code has 8 digits.'**
  String get badCode;

  /// No description provided for @problemNoConnection.
  ///
  /// In en, this message translates to:
  /// **'The office cannot be reached. Check the connection and the address.'**
  String get problemNoConnection;

  /// No description provided for @problemTrouble.
  ///
  /// In en, this message translates to:
  /// **'Something answered, but it is not the office. Check the address, or whether the Wi-Fi wants you to sign in.'**
  String get problemTrouble;

  /// No description provided for @problemWrongCode.
  ///
  /// In en, this message translates to:
  /// **'Wrong code. Check it with the office.'**
  String get problemWrongCode;

  /// No description provided for @problemCodeUsed.
  ///
  /// In en, this message translates to:
  /// **'This code was used on another phone. Ask for a new one.'**
  String get problemCodeUsed;

  /// No description provided for @problemTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong tries. Wait ten minutes.'**
  String get problemTooMany;

  /// No description provided for @problemSignedOut.
  ///
  /// In en, this message translates to:
  /// **'The office no longer knows this phone. Call the office. Your receipts are safe here.'**
  String get problemSignedOut;

  /// No description provided for @tabRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get tabRoute;

  /// No description provided for @tabVan.
  ///
  /// In en, this message translates to:
  /// **'Van'**
  String get tabVan;

  /// No description provided for @tabBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get tabBook;

  /// No description provided for @tabClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get tabClose;

  /// No description provided for @routeToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s route'**
  String get routeToday;

  /// No description provided for @allCustomers.
  ///
  /// In en, this message translates to:
  /// **'All customers'**
  String get allCustomers;

  /// No description provided for @visitedOf.
  ///
  /// In en, this message translates to:
  /// **'Visited {done} of {all}'**
  String visitedOf(int done, int all);

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @owes.
  ///
  /// In en, this message translates to:
  /// **'Owes'**
  String get owes;

  /// No description provided for @owesNothing.
  ///
  /// In en, this message translates to:
  /// **'Owes nothing'**
  String get owesNothing;

  /// No description provided for @inCredit.
  ///
  /// In en, this message translates to:
  /// **'We owe them'**
  String get inCredit;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get search;

  /// No description provided for @noRouteToday.
  ///
  /// In en, this message translates to:
  /// **'No visits are planned for today. You can sell to anyone under All customers.'**
  String get noRouteToday;

  /// No description provided for @noCustomers.
  ///
  /// In en, this message translates to:
  /// **'No customers yet. The office adds them and they arrive when there is a connection.'**
  String get noCustomers;

  /// No description provided for @nothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing with this name.'**
  String get nothingFound;

  /// No description provided for @routeDone.
  ///
  /// In en, this message translates to:
  /// **'Today\'s route is done.'**
  String get routeDone;

  /// No description provided for @sell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get sell;

  /// No description provided for @collect.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get collect;

  /// No description provided for @takeBack.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get takeBack;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @noApp.
  ///
  /// In en, this message translates to:
  /// **'No app on this phone can open this.'**
  String get noApp;

  /// No description provided for @creditLimit.
  ///
  /// In en, this message translates to:
  /// **'Credit limit'**
  String get creditLimit;

  /// No description provided for @cashOnly.
  ///
  /// In en, this message translates to:
  /// **'Cash only'**
  String get cashOnly;

  /// No description provided for @noLimit.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get noLimit;

  /// No description provided for @receiptsHere.
  ///
  /// In en, this message translates to:
  /// **'Receipts on this phone'**
  String get receiptsHere;

  /// No description provided for @noReceipts.
  ///
  /// In en, this message translates to:
  /// **'No receipts yet.'**
  String get noReceipts;

  /// No description provided for @carton.
  ///
  /// In en, this message translates to:
  /// **'Carton'**
  String get carton;

  /// No description provided for @piece.
  ///
  /// In en, this message translates to:
  /// **'Piece'**
  String get piece;

  /// No description provided for @left.
  ///
  /// In en, this message translates to:
  /// **'{quantity} left'**
  String left(String quantity);

  /// No description provided for @noneLeft.
  ///
  /// In en, this message translates to:
  /// **'None left in the van'**
  String get noneLeft;

  /// No description provided for @perCarton.
  ///
  /// In en, this message translates to:
  /// **'{count} in a carton'**
  String perCarton(int count);

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add {name}'**
  String add(String name);

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Take off {name}'**
  String remove(String name);

  /// No description provided for @howMany.
  ///
  /// In en, this message translates to:
  /// **'How many? ({unit})'**
  String howMany(String unit);

  /// No description provided for @atMost.
  ///
  /// In en, this message translates to:
  /// **'The van has {most}'**
  String atMost(String most);

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @emptyVan.
  ///
  /// In en, this message translates to:
  /// **'The van is empty. The office loads it, and that arrives with a connection.'**
  String get emptyVan;

  /// No description provided for @checkout.
  ///
  /// In en, this message translates to:
  /// **'Check and save'**
  String get checkout;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @noDiscount.
  ///
  /// In en, this message translates to:
  /// **'No discount'**
  String get noDiscount;

  /// No description provided for @discountMost.
  ///
  /// In en, this message translates to:
  /// **'The most you may take off here is {amount} pounds'**
  String discountMost(String amount);

  /// No description provided for @paidNow.
  ///
  /// In en, this message translates to:
  /// **'What do they pay now?'**
  String get paidNow;

  /// No description provided for @allCash.
  ///
  /// In en, this message translates to:
  /// **'All cash'**
  String get allCash;

  /// No description provided for @allCredit.
  ///
  /// In en, this message translates to:
  /// **'On account'**
  String get allCredit;

  /// No description provided for @partCash.
  ///
  /// In en, this message translates to:
  /// **'Part cash'**
  String get partCash;

  /// No description provided for @paidCash.
  ///
  /// In en, this message translates to:
  /// **'Paid in cash'**
  String get paidCash;

  /// No description provided for @restOnAccount.
  ///
  /// In en, this message translates to:
  /// **'Added to the balance'**
  String get restOnAccount;

  /// No description provided for @overCredit.
  ///
  /// In en, this message translates to:
  /// **'This passes the credit limit by {amount} pounds.'**
  String overCredit(String amount);

  /// No description provided for @overCreditHint.
  ///
  /// In en, this message translates to:
  /// **'You can go on. The office will see it.'**
  String get overCreditHint;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save the receipt'**
  String get save;

  /// No description provided for @saveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get saveAnyway;

  /// No description provided for @sellPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Sell to {name}'**
  String sellPageTitle(String name);

  /// No description provided for @returnPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Return from {name}'**
  String returnPageTitle(String name);

  /// No description provided for @good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get good;

  /// No description provided for @damaged.
  ///
  /// In en, this message translates to:
  /// **'Damaged'**
  String get damaged;

  /// No description provided for @goodHint.
  ///
  /// In en, this message translates to:
  /// **'Goes back on sale'**
  String get goodHint;

  /// No description provided for @deduction.
  ///
  /// In en, this message translates to:
  /// **'Taken off the value'**
  String get deduction;

  /// No description provided for @returnValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get returnValue;

  /// No description provided for @refundHow.
  ///
  /// In en, this message translates to:
  /// **'How do they get the money?'**
  String get refundHow;

  /// No description provided for @offBalance.
  ///
  /// In en, this message translates to:
  /// **'Off the balance'**
  String get offBalance;

  /// No description provided for @refundCash.
  ///
  /// In en, this message translates to:
  /// **'All in cash'**
  String get refundCash;

  /// No description provided for @refundPart.
  ///
  /// In en, this message translates to:
  /// **'Part cash'**
  String get refundPart;

  /// No description provided for @refunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded in cash'**
  String get refunded;

  /// No description provided for @notEnoughCash.
  ///
  /// In en, this message translates to:
  /// **'You hold only {amount} pounds.'**
  String notEnoughCash(String amount);

  /// No description provided for @collectTitle.
  ///
  /// In en, this message translates to:
  /// **'Collect from {name}'**
  String collectTitle(String name);

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @wholeBalance.
  ///
  /// In en, this message translates to:
  /// **'The whole balance'**
  String get wholeBalance;

  /// No description provided for @moreThanOwed.
  ///
  /// In en, this message translates to:
  /// **'This is more than they owe. They will be {amount} pounds in credit.'**
  String moreThanOwed(String amount);

  /// No description provided for @saveCollection.
  ///
  /// In en, this message translates to:
  /// **'I have the cash'**
  String get saveCollection;

  /// No description provided for @notSavedRules.
  ///
  /// In en, this message translates to:
  /// **'Not saved: the stock or the balance changed. Check the numbers.'**
  String get notSavedRules;

  /// No description provided for @receiptSale.
  ///
  /// In en, this message translates to:
  /// **'Sales receipt'**
  String get receiptSale;

  /// No description provided for @receiptReturn.
  ///
  /// In en, this message translates to:
  /// **'Return receipt'**
  String get receiptReturn;

  /// No description provided for @receiptCollection.
  ///
  /// In en, this message translates to:
  /// **'Cash receipt'**
  String get receiptCollection;

  /// No description provided for @receiptClose.
  ///
  /// In en, this message translates to:
  /// **'Day close'**
  String get receiptClose;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @rep.
  ///
  /// In en, this message translates to:
  /// **'Rep'**
  String get rep;

  /// No description provided for @item.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get item;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @balanceAfter.
  ///
  /// In en, this message translates to:
  /// **'Balance after this receipt'**
  String get balanceAfter;

  /// No description provided for @receivedFrom.
  ///
  /// In en, this message translates to:
  /// **'Received from {name}'**
  String receivedFrom(String name);

  /// No description provided for @notTax.
  ///
  /// In en, this message translates to:
  /// **'This is not a tax invoice'**
  String get notTax;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Send receipt'**
  String get share;

  /// No description provided for @shareReport.
  ///
  /// In en, this message translates to:
  /// **'Send the report'**
  String get shareReport;

  /// No description provided for @shareText.
  ///
  /// In en, this message translates to:
  /// **'{kind} {number}, {company}'**
  String shareText(String kind, String number, String company);

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone'**
  String get saved;

  /// No description provided for @allArrived.
  ///
  /// In en, this message translates to:
  /// **'The office has everything'**
  String get allArrived;

  /// No description provided for @arrivedMark.
  ///
  /// In en, this message translates to:
  /// **'The office has it'**
  String get arrivedMark;

  /// No description provided for @allArrivedAt.
  ///
  /// In en, this message translates to:
  /// **'The office has everything · {time}'**
  String allArrivedAt(String time);

  /// No description provided for @nothingYet.
  ///
  /// In en, this message translates to:
  /// **'No receipts yet'**
  String get nothingYet;

  /// No description provided for @willSend.
  ///
  /// In en, this message translates to:
  /// **'They go by themselves when there is a connection.'**
  String get willSend;

  /// No description provided for @sending.
  ///
  /// In en, this message translates to:
  /// **'Sending now…'**
  String get sending;

  /// No description provided for @sendNow.
  ///
  /// In en, this message translates to:
  /// **'Send now'**
  String get sendNow;

  /// No description provided for @refusedNote.
  ///
  /// In en, this message translates to:
  /// **'The office did not take some receipts. Call them with the marked numbers.'**
  String get refusedNote;

  /// No description provided for @refusedMark.
  ///
  /// In en, this message translates to:
  /// **'Not taken by the office'**
  String get refusedMark;

  /// No description provided for @waitingMark.
  ///
  /// In en, this message translates to:
  /// **'Not sent yet'**
  String get waitingMark;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @lastSent.
  ///
  /// In en, this message translates to:
  /// **'Last reached the office: {time}'**
  String lastSent(String time);

  /// No description provided for @neverSent.
  ///
  /// In en, this message translates to:
  /// **'This phone has not reached the office yet.'**
  String get neverSent;

  /// No description provided for @practiceNetwork.
  ///
  /// In en, this message translates to:
  /// **'Practice connection'**
  String get practiceNetwork;

  /// No description provided for @practiceOff.
  ///
  /// In en, this message translates to:
  /// **'Off: as if the phone had no internet. Receipts wait here.'**
  String get practiceOff;

  /// No description provided for @practiceOn.
  ///
  /// In en, this message translates to:
  /// **'On: receipts reach a pretend office inside the app.'**
  String get practiceOn;

  /// No description provided for @bookTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt book'**
  String get bookTitle;

  /// No description provided for @bookNumber.
  ///
  /// In en, this message translates to:
  /// **'Book number {number}'**
  String bookNumber(int number);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @sinceClose.
  ///
  /// In en, this message translates to:
  /// **'Since the last closing'**
  String get sinceClose;

  /// No description provided for @before.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get before;

  /// No description provided for @vanTitle.
  ///
  /// In en, this message translates to:
  /// **'In the van'**
  String get vanTitle;

  /// No description provided for @vanEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no goods in the van.'**
  String get vanEmpty;

  /// No description provided for @loadedToday.
  ///
  /// In en, this message translates to:
  /// **'Loaded today'**
  String get loadedToday;

  /// No description provided for @damagedInVan.
  ///
  /// In en, this message translates to:
  /// **'Damaged, going back'**
  String get damagedInVan;

  /// No description provided for @closeTitle.
  ///
  /// In en, this message translates to:
  /// **'Close the day'**
  String get closeTitle;

  /// No description provided for @openSince.
  ///
  /// In en, this message translates to:
  /// **'Since {time}'**
  String openSince(String time);

  /// No description provided for @cashExpected.
  ///
  /// In en, this message translates to:
  /// **'Cash you should have'**
  String get cashExpected;

  /// No description provided for @cashSales.
  ///
  /// In en, this message translates to:
  /// **'Cash sales'**
  String get cashSales;

  /// No description provided for @collections.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get collections;

  /// No description provided for @refunds.
  ///
  /// In en, this message translates to:
  /// **'Refunds'**
  String get refunds;

  /// No description provided for @openingCash.
  ///
  /// In en, this message translates to:
  /// **'Carried over from the old phone'**
  String get openingCash;

  /// No description provided for @goodsExpected.
  ///
  /// In en, this message translates to:
  /// **'Goods that should be left'**
  String get goodsExpected;

  /// No description provided for @opening.
  ///
  /// In en, this message translates to:
  /// **'Opening'**
  String get opening;

  /// No description provided for @loaded.
  ///
  /// In en, this message translates to:
  /// **'Loaded'**
  String get loaded;

  /// No description provided for @sold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get sold;

  /// No description provided for @returned.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get returned;

  /// No description provided for @shouldBe.
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get shouldBe;

  /// No description provided for @startCount.
  ///
  /// In en, this message translates to:
  /// **'Start counting'**
  String get startCount;

  /// No description provided for @countTitle.
  ///
  /// In en, this message translates to:
  /// **'Count goods and cash'**
  String get countTitle;

  /// No description provided for @matches.
  ///
  /// In en, this message translates to:
  /// **'Matches'**
  String get matches;

  /// No description provided for @typeCount.
  ///
  /// In en, this message translates to:
  /// **'Type the count'**
  String get typeCount;

  /// No description provided for @countOf.
  ///
  /// In en, this message translates to:
  /// **'Count of {name}'**
  String countOf(String name);

  /// No description provided for @cashInHand.
  ///
  /// In en, this message translates to:
  /// **'Cash in your hand'**
  String get cashInHand;

  /// No description provided for @countCash.
  ///
  /// In en, this message translates to:
  /// **'Count the cash'**
  String get countCash;

  /// No description provided for @toCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 thing left to count} other{{count} things left to count}}'**
  String toCount(int count);

  /// No description provided for @closeNow.
  ///
  /// In en, this message translates to:
  /// **'Close the day'**
  String get closeNow;

  /// No description provided for @closeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Close the day?'**
  String get closeQuestion;

  /// No description provided for @closeAllMatch.
  ///
  /// In en, this message translates to:
  /// **'Everything matches. A new day starts with the goods you counted.'**
  String get closeAllMatch;

  /// No description provided for @closeDifferences.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 count is different} other{{count} counts are different}}. The office will see it.'**
  String closeDifferences(int count);

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @dayChanged.
  ///
  /// In en, this message translates to:
  /// **'Goods arrived or a receipt was written while you counted. Count again from the start.'**
  String get dayChanged;

  /// No description provided for @nothingToClose.
  ///
  /// In en, this message translates to:
  /// **'Nothing happened since the last closing.'**
  String get nothingToClose;

  /// No description provided for @counted.
  ///
  /// In en, this message translates to:
  /// **'Counted'**
  String get counted;

  /// No description provided for @difference.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get difference;

  /// No description provided for @noDifference.
  ///
  /// In en, this message translates to:
  /// **'No difference'**
  String get noDifference;

  /// No description provided for @short.
  ///
  /// In en, this message translates to:
  /// **'{quantity} short'**
  String short(String quantity);

  /// No description provided for @over.
  ///
  /// In en, this message translates to:
  /// **'{quantity} over'**
  String over(String quantity);

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @company.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get company;

  /// No description provided for @companyPhone.
  ///
  /// In en, this message translates to:
  /// **'Company phone'**
  String get companyPhone;

  /// No description provided for @discountLimit.
  ///
  /// In en, this message translates to:
  /// **'Your discount limit'**
  String get discountLimit;

  /// No description provided for @leaveDemo.
  ///
  /// In en, this message translates to:
  /// **'Leave the demo'**
  String get leaveDemo;

  /// No description provided for @leaveDemoHint.
  ///
  /// In en, this message translates to:
  /// **'This erases the demo receipts from this phone.'**
  String get leaveDemoHint;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutHint.
  ///
  /// In en, this message translates to:
  /// **'Receipts that arrived stay with the office. Signing in again needs a new code.'**
  String get signOutHint;

  /// No description provided for @signOutBlocked.
  ///
  /// In en, this message translates to:
  /// **'Some receipts have not reached the office. Send them first, then sign out.'**
  String get signOutBlocked;

  /// No description provided for @licences.
  ///
  /// In en, this message translates to:
  /// **'Font and library licences'**
  String get licences;

  /// No description provided for @demoBadge.
  ///
  /// In en, this message translates to:
  /// **'Demo'**
  String get demoBadge;

  /// No description provided for @pounds.
  ///
  /// In en, this message translates to:
  /// **'pounds'**
  String get pounds;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @pagePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get pagePhone;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @cartons.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 carton} other{{count} cartons}}'**
  String cartons(int count);

  /// No description provided for @pieces.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 piece} other{{count} pieces}}'**
  String pieces(int count);

  /// No description provided for @unsent.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 receipt not sent yet} other{{count} receipts not sent yet}}'**
  String unsent(int count);
}

class _WordsDelegate extends LocalizationsDelegate<Words> {
  const _WordsDelegate();

  @override
  Future<Words> load(Locale locale) {
    return SynchronousFuture<Words>(lookupWords(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_WordsDelegate old) => false;
}

Words lookupWords(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return WordsAr();
    case 'en':
      return WordsEn();
  }

  throw FlutterError(
    'Words.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
