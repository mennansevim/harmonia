/// Outside the browser there is nothing to download into; the dashboard
/// copies the text to the clipboard instead.
bool get canDownloadFiles => false;

void downloadTextFile(String name, String text, {String mime = 'text/plain'}) {
  throw UnsupportedError('File download is only available in the browser');
}
