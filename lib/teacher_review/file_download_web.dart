import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

bool get canDownloadFiles => true;

/// Saves [text] as a file through the browser's own download.
void downloadTextFile(String name, String text, {String mime = 'text/plain'}) {
  final bytes = utf8.encode(text);
  final blob = web.Blob(
    [bytes.toJS].toJS,
    web.BlobPropertyBag(type: '$mime;charset=utf-8'),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = name;
  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);
}
