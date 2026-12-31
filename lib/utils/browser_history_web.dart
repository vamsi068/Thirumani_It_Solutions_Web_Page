import 'dart:js_interop';
import 'package:web/web.dart' as web;

const Set<String> _knownRoutes = {
  '/',
  '/about',
  '/services',
  '/portfolio',
  '/pricing',
  '/blog',
  '/contact',
};

String _basePrefix() {
  final baseEl = web.document.querySelector('base');
  final href = baseEl?.getAttribute('href') ?? '/';
  final parsed = Uri.tryParse(href);
  var path = parsed?.path ?? '/';
  if (!path.startsWith('/')) path = '/$path';
  if (path.endsWith('/') && path.length > 1) {
    path = path.substring(0, path.length - 1);
  }
  return path == '/' ? '' : path;
}

String _extractRoute(String rawPathname) {
  var path = rawPathname.trim();
  final prefix = _basePrefix();
  if (prefix.isNotEmpty && path.startsWith(prefix)) {
    path = path.substring(prefix.length);
  }
  if (path.isEmpty) return '/';
  if (!path.startsWith('/')) path = '/$path';
  if (path.endsWith('.html')) {
    path = path.substring(0, path.length - 5);
  }
  if (path.endsWith('/index')) {
    path = path.substring(0, path.length - 6);
  }
  if (path.length > 1 && path.endsWith('/')) {
    path = path.substring(0, path.length - 1);
  }
  if (path.isEmpty) return '/';
  final lower = path.toLowerCase();
  return _knownRoutes.contains(lower) ? lower : '/';
}

String readBrowserRoute() {
  try {
    return _extractRoute(web.window.location.pathname);
  } catch (_) {
    return '/';
  }
}

void syncBrowserRoute({
  required String route,
  required String title,
  required String description,
  required String canonicalUrl,
  bool pushHistory = true,
}) {
  try {
    web.document.title = title;

    final metaDesc = web.document.querySelector('meta[name="description"]');
    metaDesc?.setAttribute('content', description);

    final canonical = web.document.querySelector('link[rel="canonical"]');
    canonical?.setAttribute('href', canonicalUrl);

    final ogTitle = web.document.querySelector('meta[property="og:title"]');
    ogTitle?.setAttribute('content', title);

    final ogDesc = web.document.querySelector('meta[property="og:description"]');
    ogDesc?.setAttribute('content', description);

    final ogUrl = web.document.querySelector('meta[property="og:url"]');
    ogUrl?.setAttribute('content', canonicalUrl);

    final prefix = _basePrefix();
    final targetPath = route == '/'
        ? (prefix.isEmpty ? '/' : '$prefix/')
        : '$prefix$route';

    if (web.window.location.pathname != targetPath) {
      if (pushHistory) {
        web.window.history.pushState(null, '', targetPath);
      } else {
        web.window.history.replaceState(null, '', targetPath);
      }
    }
  } catch (_) {}
}

void Function() listenBrowserPopState(void Function(String route) onRoute) {
  final listener = ((web.Event _) {
    onRoute(readBrowserRoute());
  }).toJS;
  web.window.addEventListener('popstate', listener);
  return () {
    web.window.removeEventListener('popstate', listener);
  };
}
