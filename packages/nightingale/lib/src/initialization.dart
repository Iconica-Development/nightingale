import "dart:io";

import "package:nightingale/src/utils.dart";

final _toolFile = File(Directory.current.uri.resolve("tool/nightingale.dart").toFilePath());
const _toolFileContents = """
import "package:nightingale/nightingale.dart";

Future<MigrationRunner> _getMigrationRunner() async  => throw UnimplementedError();

Future<void> main(List<String> arguments) async {
  final runner = await _getMigrationRunner();
  await runner.execute(arguments);
}
""";

final _migrationsFile = File(Directory.current.uri.resolve("migrations/migrations.dart").toFilePath());
const _migrationsFileContents = """
import "0/migration.dart" as m0;

final migrations = [
  m0.migration,
];
""";

final _initialMigrationFile = File(Directory.current.uri.resolve("migrations/0/migration.dart").toFilePath());
const _migrationFileContents = """
import "package:nightingale/nightingale.dart";

final migration = Migration.multi(
  "Initial migration",
  migrations: [],
);
""";

final _requiredFiles = [_toolFile, _migrationsFile, _initialMigrationFile];

Future<void> initialize() async {
  final existingFiles = _requiredFiles.where((value) => value.existsSync());
  if (existingFiles.length == _requiredFiles.length) {
    return writeError("Nightingale is already initialized.");
  }

  if (existingFiles.isNotEmpty) {
    writeError("Cannot initialize Nightingale because these files exist:");
    for (final file in existingFiles) {
      writeError("- ${file.path}");
    }
    exitCode = 1;
    return;
  }

  await _toolFile.parent.create(recursive: true);
  await _migrationsFile.parent.create(recursive: true);
  await _initialMigrationFile.parent.create(recursive: true);

  await _toolFile.writeAsString(_toolFileContents);
  await _migrationsFile.writeAsString(_migrationsFileContents);
  await _initialMigrationFile.writeAsString(_migrationFileContents);

  writeOut("Nightingale has been initialized:");
  writeOut("Created ${_toolFile.path}");
  writeOut("Created ${_migrationsFile.path}");
  writeOut("Created ${_migrationsFile.path}");
}
