import "dart:io";

import "package:args/args.dart";

void writeOut(String message) => stdout.writeln(message);
void writeError(String message) => stderr.writeln(message);

extension GetCommandArgResultAs on ArgResults {
  T? get<T>(String key) =>
      switch (command![key]) {
            null => null,
            final value when (T == bool) => bool.tryParse("$value"),
            final value when (T == num) => num.tryParse("$value"),
            final value when (T == double) => double.tryParse("$value"),
            final value when (T == int) => int.tryParse("$value"),
            final value when (T == String) => "$value",
            _ => null,
          }
          as T?;
}
