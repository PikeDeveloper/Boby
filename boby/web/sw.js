const CACHE_NAME = 'boby-pwa-v1';

const APP_SHELL_URLS = [
  './',
  'index.html',
  'manifest.json',
  'favicon.png',
  'assets/assets/backgrounds/grass.jpg',
  'assets/assets/backgrounds/soft.jpg',
  'assets/assets/boby_app_logo.png',
  'assets/assets/settings_icon.png',
  'assets/assets/icon_burger.png',
  'assets/assets/shadow_icon.png',
  'assets/assets/discover_icon.png',
  'assets/assets/puzzle_icon.png',
  'assets/assets/sounds_icon.png',
  'assets/assets/memory_icon.png',
  'assets/assets/letters_soup_icon.png',
  'assets/assets/tales_icon.png',
  'assets/assets/word_guess_icon.png',
  'assets/assets/scramble_icon.png',
  'assets/assets/color_match_icon.png',
  'assets/assets/number_match_icon.png',
  'assets/assets/letter_match_icon.png',
  'assets/assets/letters_2/M.png',
  'assets/assets/letters_2/E.png',
  'assets/assets/letters_2/N.png',
  'assets/assets/letters_2/U.png',
];

self.addEventListener('install', (event) => {
  self.skipWaiting();
  event.waitUntil(
    caches.open(CACHE_NAME).then(async (cache) => {
      // Cache individually so a missing optional asset never aborts SW install
      await Promise.all(
        APP_SHELL_URLS.map((url) =>
          cache.add(url).catch(() => {})
        )
      );
    })
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((keys) =>
      Promise.all(
        keys
          .filter((key) => key !== CACHE_NAME)
          .map((key) => caches.delete(key))
      )
    ).then(() => self.clients.claim())
  );
});

function isCacheFirstAsset(url) {
  const path = url.pathname;
  return (
    path.includes('/assets/') ||
    path.includes('/canvaskit/') ||
    path.includes('/icons/') ||
    path.includes('/splash/') ||
    url.hostname === 'fonts.gstatic.com' ||
    url.hostname === 'www.gstatic.com'
  );
}

function isNetworkFirstFile(url) {
  const path = url.pathname;
  return (
    path === '/' ||
    path.endsWith('/index.html') ||
    path.endsWith('/flutter_bootstrap.js') ||
    path.endsWith('/version.json') ||
    path.endsWith('/sw.js')
  );
}

self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET') return;

  const url = new URL(request.url);
  const isSameOrigin = url.origin === self.location.origin;
  const isAllowedCdn =
    url.hostname === 'fonts.gstatic.com' ||
    url.hostname === 'fonts.googleapis.com' ||
    url.hostname === 'www.gstatic.com';

  if (!isSameOrigin && !isAllowedCdn) return;

  if (url.pathname.endsWith('/sw.js')) return;

  if (isNetworkFirstFile(url) || request.mode === 'navigate') {
    event.respondWith(
      fetch(request)
        .then((response) => {
          if (response && response.ok) {
            const copy = response.clone();
            caches.open(CACHE_NAME).then((cache) => cache.put(request, copy));
          }
          return response;
        })
        .catch(() => caches.match(request))
    );
    return;
  }

  if (isCacheFirstAsset(url)) {
    event.respondWith(
      caches.match(request).then((cached) => {
        if (cached) return cached;
        return fetch(request).then((response) => {
          if (response && (response.ok || response.type === 'opaque')) {
            const copy = response.clone();
            caches.open(CACHE_NAME).then((cache) => cache.put(request, copy));
          }
          return response;
        });
      })
    );
    return;
  }

  // Stale-while-revalidate for main.dart.js and remaining same-origin scripts
  event.respondWith(
    caches.match(request).then((cached) => {
      const networkFetch = fetch(request)
        .then((response) => {
          if (response && response.ok) {
            const copy = response.clone();
            caches.open(CACHE_NAME).then((cache) => cache.put(request, copy));
          }
          return response;
        })
        .catch(() => cached);

      return cached || networkFetch;
    })
  );
});
