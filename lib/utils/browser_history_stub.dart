// Non-web stub for browser history and SEO document metadata sync.

String readBrowserRoute() => '/';

void syncBrowserRoute({
  required String route,
  required String title,
  required String description,
  required String canonicalUrl,
  bool pushHistory = true,
}) {}

void Function() listenBrowserPopState(void Function(String route) onRoute) {
  return () {};
}
