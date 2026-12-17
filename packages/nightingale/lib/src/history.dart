import "package:meta/meta.dart";
import "package:nightingale/src/utils.dart";

abstract class MigrationHistory<T> {
  const MigrationHistory();

  Future<void> init(T database);
  Future<int?> lastVersion(T database);

  @mustCallSuper
  Future<void> record(T database, int version, String name) async => writeOut("Applied migration <$version:$name>.");

  @mustCallSuper
  Future<void> remove(T database, int version, String name) async => writeOut("Undid migration <$version:$name>.");
}
