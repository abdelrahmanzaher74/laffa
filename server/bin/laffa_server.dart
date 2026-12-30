import 'dart:io';

import 'package:laffa_core/laffa_core.dart';
import 'package:laffa_server/laffa_server.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:sqlite3/sqlite3.dart';

const _help = '''
Laffa, the office side.

  dart run laffa_server            start the office
  dart run laffa_server --demo     start with a made-up company, in a file of its own

  --port 8080        the port to listen on
  --data <folder>    where to keep the records (default: data)
  --new-password     make a new office password, for when the old one is lost
''';

Future<void> main(List<String> args) async {
  String option(String name, String otherwise) {
    final at = args.indexOf(name);
    return at >= 0 && at + 1 < args.length ? args[at + 1] : otherwise;
  }

  if (args.contains('--help') || args.contains('-h')) return stdout.write(_help);
  final port = int.tryParse(option('--port', '8080'));
  if (port == null) return stdout.write(_help);

  final demo = args.contains('--demo');
  final folder = Directory(option('--data', 'data'))..createSync(recursive: true);
  final file = File('${folder.path}/${demo ? 'demo' : 'office'}.db');
  final isNew = !file.existsSync();
  final office = Office(sqlite3.open(file.path));

  if (!office.hasPassword || args.contains('--new-password')) {
    final password = newPassword();
    office.setPassword(password);
    stdout.writeln('Office password: $password   (shown once, change it in Settings)');
  }
  if (demo) {
    if (isNew) fillWithDemo(office, arabic: !args.contains('--english'));
    for (final r in office.reps().where((r) => r.book == null)) {
      stdout.writeln('Sign-in code for ${r.rep.name}: ${office.newCode(r.rep.id)}');
    }
  }

  final server = await io.serve(OfficeWeb(office).call, InternetAddress.anyIPv4, port);
  server.autoCompress = true;
  stdout.writeln('The office is open at http://localhost:${server.port}');
  for (final network in await NetworkInterface.list(type: InternetAddressType.IPv4)) {
    for (final address in network.addresses.where((a) => officeAddress('http://${a.address}') != null)) {
      stdout.writeln('Phones on the same network: http://${address.address}:${server.port}');
    }
  }

  await ProcessSignal.sigint.watch().first;
  await server.close(force: true);
  office.close();
  exit(0);
}
