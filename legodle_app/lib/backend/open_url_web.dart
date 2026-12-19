// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:html';

/// Opens [url] in a new tab that cannot reach back to this page.
void openInNewTab(String url) {
  window.open(url, '_blank', 'noopener');
}
