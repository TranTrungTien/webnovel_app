/// [WEB_UI_PLACEHOLDER] Windows single-instance and native window APIs are
/// disabled for the browser preview.
typedef SingleInstanceCheck = Future<void> Function(
    Future<void> Function() quit);

Future<bool> ensureSingleInstance({
  SingleInstanceCheck? check,
  Future<void> Function()? quit,
}) async =>
    true;

Future<void> quitApp({
  Duration fallback = const Duration(seconds: 5),
  bool? windows,
  bool Function()? closeWindow,
  void Function()? forceExit,
}) async {}

bool closeMainWindow() => false;
