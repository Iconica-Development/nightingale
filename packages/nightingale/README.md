# Nightingale

This package is meant to manage migrations for you. 
It does NOT generate the migrations, you have to write those yourself. As well as the reverse of the operation.

## Setup

1. Add the dependency `nightingale` and optionally also depend on one of the default implementations:
  - postgres_nightingale

2. Run `dart run nightingale init` to create `tool/nightingale.dart` and `migrations/migrations.dart`.
3. Implement `_getMigrationRunner()` in `tool/nightingale.dart` to provide your database and migrations. Add your migration definitions to `migrations/migrations.dart`. The generated `main` passes command arguments to the returned runner:

```dart
Future<MigrationRunner> _getMigrationRunner() async  => throw UnimplementedException();

Future<void> main(List<String> arguments) async {
  final runner = await _getMigrationRunner();
  await runner.execute(arguments);
}
```

4. Create implementations for database, history and context generator.
5. Decide on a structure to adhere to for the migrations (e.g.: `$cwd/migrations/N`) and pass those to the runner.

# How to use

Running `dart run nightingale` will give you the available commands.

For now those are

- `dart run nightingale init`
- `dart run nightingale status`
- `dart run nightingale migrate [--from 0 --until 5]`
- `dart run nightingale rollback [--until 0]`
