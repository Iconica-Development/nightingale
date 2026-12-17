import "dart:io";

import "package:nightingale/src/initialization.dart";
import "package:nightingale/src/utils.dart";

Future<void> main(List<String> args) => switch (args) {
  ["init", ...] || ["initialize", ...] => initialize(),
  final _ => _runProjectCommand(args),
};

Future<void> _runProjectCommand(List<String> args) async {
  final path = Directory.current.uri.resolve("tool/nightingale.dart").toFilePath();
  if (!File(path).existsSync()) {
    writeError(
      "Error: $path not found.\n"
      "Create this file to provide migrations and database connection.",
    );
    exit(2);
  }

  final process = await Process.start(
    "dart",
    ["run", path, ...args],
    runInShell: true,
    workingDirectory: Directory.current.path,
  );

  await stdout.addStream(process.stdout);
  await stderr.addStream(process.stderr);

  exit(await process.exitCode);
}
