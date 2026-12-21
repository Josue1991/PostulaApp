import 'dart:html' as html;

Future<void> openDriveAuthorization(String url) async {
  html.window.open(url, '_blank');
}
