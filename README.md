# Laffa (لفّة)

An Android app for sales reps who sell from a van. Orders, cash collection and van stock work with no internet at all, and everything reaches the office later, once.

*Laffa* is what an Egyptian rep calls the daily round. The app is in Arabic first, right to left, with English as a second language.

![Four Laffa screens](docs/screens.png)

[**Download the APK**](https://github.com/abdelrahmanzaher74/laffa/releases/latest) (Android 7 or later). `laffa-1.0.0.apk` is for almost every phone. If it does not install on an old one, take `laffa-1.0.0-old-phones.apk`

## Try it without a server

Open the app and choose **Try it with a demo company**. It has a loaded van, ten products and nine customers, all made up. The demo starts with its practice connection off, so receipts pile up in the book. Turn it on in the **Book** tab and watch them go.

## Features

- **Today's route**: the customers to visit, in order, with what each one owes. The address opens in the map app and the phone number in the dialler
- **Selling**: only what is really in the van, by carton or by piece, with a discount up to the rep's limit. It warns when a customer passes the credit limit, and the rep decides
- **Returns**: goods in good order go back on sale, damaged ones are counted apart
- **Collecting**: cash against a balance, with a numbered receipt
- **Receipts**: a picture in Arabic or English, sent through WhatsApp or any other app
- **End of day**: what was in the van, loaded, sold and returned, what should be left, and what cash should be in hand. The rep counts, and sees every difference
- **The office**: a web page for products, customers, loading vans, and seeing sales, collections and differences

## How it works offline

The phone writes to its own database first, always. A receipt, its place in the outbox, the stock and the next receipt number are saved in one transaction, before the receipt is shown.

**The outbox.** A receipt leaves it only when the office confirms it. The bottom of the screen always says how many have not been sent. The app sends after every receipt, when it comes back to the screen, and again and again while it is open.

**Sending twice is safe.** Every receipt has an id made on the phone. If the connection breaks before the answer arrives, the phone sends it again, and the office answers "I have it" without counting it twice.

**Receipt numbers.** When a phone signs in, the office hands it a receipt book of its own. Number `12-0045` is sheet 45 of book 12. No two phones share a book, so numbers stay unique while many reps are offline, and the office notices a missing sheet.

**When the office and a phone change things at the same time:**

| What | Who decides |
| --- | --- |
| Products, prices, customers, limits | The office. The phone takes them when it has a connection |
| Sales, returns, collections, closed days | The phone. What happened in a shop has happened, so the office records it even when it breaks a limit, and marks it for a look |
| The price on a receipt | Stays what the customer was told, even if the office changed it meanwhile. The office sees a mark |
| A customer's balance | Nobody overwrites it. It is the sum of the receipts and the office's corrections, so changes on both sides stay |
| What is in the van | The same: loads, minus sales, plus returns, plus the differences from each count |

A saved receipt cannot be edited or deleted. A mistake is put right with a return, or by the office with a correction that stays on record.

## Run the office

You need the [Dart SDK](https://dart.dev/get-dart) 3.13 or later, which comes with Flutter.

```bash
cd server
dart run laffa_server --demo
```

It prints the office password, a sign-in code for each rep, and the address for phones on the same network. Without `--demo` it starts empty. All the records are in one file in `server/data/`, so a backup is a copy of that folder while the server is stopped.

Phones may use plain `http` only inside a local network. Over the internet the app accepts only `https`, so put the server behind something that adds it, such as Caddy.

## How it is built

Flutter, Bloc, Drift (SQLite) and Dart on both sides.

| Folder | What is in it |
| --- | --- |
| `core` | The rules in plain Dart, with no Flutter, database or network: money, stock, credit, discounts, returns, the end-of-day sums, and the messages between phone and office |
| `app` | The Android app: the database, the outbox and the screens |
| `server` | The office: a small server and its web page, with no JavaScript |

Money is a whole number of piastres everywhere, never a decimal fraction. The phone and the office use the same `core`, so they cannot add up differently.

## Tests

```bash
cd core && dart test
cd server && dart test
cd app && flutter test
```

- The rules, including hundreds of random days whose sums must agree
- The phone's own database and outbox against the real server over HTTP: the connection cut before the answer arrives, the app killed in the middle of sending, the same batch twice, a receipt written while the office is answering, and the office down for a day
- A whole day through every screen, in both languages, at normal and double font size
- On Android 8 and Android 16 emulators, a day inside the app. Then a [script](.github/try-release.py) installs the release build, sells and collects in airplane mode, kills the app, brings the connection back, and checks that the office has exactly those receipts

All of it runs on every push.

## What it does not do

- It is not a tax invoice, and says so on every receipt. There is no connection to the Egyptian e-invoice or e-receipt systems
- It does not track where the rep is
- No online payment and no Bluetooth printing
- It sends while it is open, not in the background
- A load reaches the phone when it has a connection, so open the app before leaving the warehouse
- A rep who changes phones should send everything from the old one first. Receipts that arrive later are recorded and marked, but the new phone's van does not know about them until the next count
- Tested on emulators, not yet on a physical phone or with a real company

## Licences

The app uses the [Rubik](app/licenses/Rubik-OFL.txt), [Lalezar](app/licenses/Lalezar-OFL.txt) and [Courier Prime](app/licenses/CourierPrime-OFL.txt) fonts under the SIL Open Font License.

Laffa is a personal project. The company, the customers and the phone numbers in the demo are made up.
