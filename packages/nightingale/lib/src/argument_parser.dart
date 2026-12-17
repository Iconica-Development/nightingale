import "package:args/args.dart";

ArgParser getNightingaleArgsParser() {
  final parser = ArgParser(usageLineLength: 80);

  parser.addCommand("status");

  parser.addCommand("migrate").addOption("until", abbr: "u", help: "Run migrations until version", valueHelp: "N");
  parser.addCommand("rollback").addOption("until", abbr: "u", help: "Rollback until version", valueHelp: "N");

  return parser;
}
