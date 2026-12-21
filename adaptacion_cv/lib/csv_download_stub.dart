Future<void> downloadCsv(String filename, String content) async {
  throw UnsupportedError('La descarga CSV solo está disponible en Flutter Web');
}

Future<void> downloadFile(String filename, List<int> bytes, String mimeType) {
  throw UnsupportedError('La descarga solo está disponible en Flutter Web');
}
