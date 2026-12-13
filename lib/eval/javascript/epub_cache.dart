import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

/// Returns the epub at [url], downloading it into [directory] on first use.
/// The file is named from the URL alone, so a caller cannot choose a path,
/// and only a complete 200 response is kept.
Future<Uint8List> fetchEpubBytes(
  http.Client client,
  Directory directory,
  String url,
  Map<String, String>? headers,
) async {
  final name = sha1.convert(url.codeUnits).toString();
  final file = File(p.join(directory.path, '$name.epub'));
  if (await file.exists()) return await file.readAsBytes();

  final response = await client.get(Uri.parse(url), headers: headers);
  if (response.statusCode != 200) {
    throw HttpException('HTTP ${response.statusCode}', uri: Uri.parse(url));
  }
  final partial = File('${file.path}.part');
  await partial.writeAsBytes(response.bodyBytes, flush: true);
  await partial.rename(file.path);
  return response.bodyBytes;
}
