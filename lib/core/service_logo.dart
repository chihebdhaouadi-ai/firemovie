import 'package:flutter/foundation.dart' show kIsWeb;

/// Where to load a service's logo from. The logo host sends browsers some
/// files without leave to draw them, so the web app reads them through its
/// own address (`cloudflare/web.js`).
String serviceLogoUrl(String url, {bool web = kIsWeb}) {
  const host = 'https://cdn.watchmode.com/provider_logos/';
  if (!web || !url.startsWith(host)) return url;
  return Uri.base.resolve('/logos/${url.substring(host.length)}').toString();
}
