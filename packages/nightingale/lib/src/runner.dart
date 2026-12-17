import "dart:async";
import "dart:io";

import "package:nightingale/src/argument_parser.dart";
import "package:nightingale/src/context.dart";
import "package:nightingale/src/history.dart";
import "package:nightingale/src/migration.dart";

const instructions = """
Usage: dart run bin/migrate.dart <command> [options]

Commands:
  migrate   [--from N] [--until N]  Run forward migrations
  rollback  [--until N]             Run reverse migrations
  status                            Show migration status
""";

final _nightingaleArgsParser = getNightingaleArgsParser();

class MigrationRunner<T> {
  const MigrationRunner({
    required this.database,
    required this.contextGenerator,
    required this.migrations,
    required this.history,
  });

  final T database;
  final FutureOr<MigrationContext<T>> Function(T value) contextGenerator;
  final List<Migration<T>> migrations;
  final MigrationHistory<T> history;

  Future<void> migrate({int? from, int? until}) async {
    await history.init(database);

    final last = await history.lastVersion(database);
    final start = from ?? (last != null ? last + 1 : 0);
    final end = until ?? migrations.length;

    if (until != null && until < 0) {
      return writeError("until must be a non-negative number");
    }

    if (start >= migrations.length) {
      return writeOut("No migrations to run.");
    }

    writeOut("Running migrations...");
    final databaseContext = await contextGenerator(database);
    for (var i = start; i < end && i < migrations.length; i++) {
      await databaseContext.runTransaction((session) async {
        final migration = migrations[i];
        await migration.forward(session);
        await history.record(session.context, i, migration.name);
      });
    }
  }

  Future<void> rollback({int? until}) async {
    writeOut("$until");
    await history.init(database);

    final last = await history.lastVersion(database);
    if (last == null) {
      return writeError("Nothing to roll back.");
    }

    writeOut("Rolling back migrations...");
    final end = until ?? -1;
    if (end < -1) {
      return writeError("--until must be an integer of at least -1");
    }

    final databaseContext = await contextGenerator(database);
    for (var i = last; i > end && i >= 0; i--) {
      await databaseContext.runTransaction((session) async {
        final migration = migrations[i];
        await migration.backward?.call(session);
        await history.remove(session.context, i, migration.name);
      });
    }
  }

  Future<List<Map<String, dynamic>>> getStatus() async {
    await history.init(database);
    final last = await history.lastVersion(database) ?? -1;

    return [
      for (var i = 0; i < migrations.length; i++) ...[
        {
          "index": i,
          "name": migrations[i].name,
          "applied": i <= last,
        },
      ],
    ];
  }

  Future<void> execute(List<String> arguments) async {
    if (arguments.isEmpty) return writeOut(instructions);

    final results = _nightingaleArgsParser.parse(arguments);
    switch (results.command?.name) {
      case "migrate":
        await migrate(
          from: results.get<int>("from"),
          until: results.get<int>("until"),
        );
        return;

      case "rollback":
        await rollback(until: results.get<int>("until"));
        return;

      case "status":
        writeOut("Checking migration status...");
        final status = await getStatus();
        for (final row in status) {
          final {
            "index": int index,
            "name": String name,
            "applied": bool applied,
          } = row;
          writeOut('[${applied ? "×" : " "}]\t$index: $name');
        }
        return;

      default:
        writeError("`${arguments.first}` command unknown.\n");
        return writeError(instructions);
    }
  }
}
