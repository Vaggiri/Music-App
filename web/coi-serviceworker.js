// Custom Aether COI Service Worker
// Simplified for Flutter dev environments to force SharedArrayBuffer support.

if (typeof window === 'undefined') {
  // --- Service Worker Side ---
  self.addEventListener('install', () => self.skipWaiting());
  self.addEventListener('activate', (event) => event.waitUntil(self.clients.claim()));

  self.addEventListener('fetch', (event) => {
    if (event.request.cache === 'only-if-cached' && event.request.mode !== 'same-origin') return;

    event.respondWith(
      fetch(event.request)
        .then((response) => {
          if (response.status === 0) return response;

          // Inject the critical security headers
          const newHeaders = new Headers(response.headers);
          newHeaders.set('Cross-Origin-Embedder-Policy', 'credentialless');
          newHeaders.set('Cross-Origin-Opener-Policy', 'same-origin');
          
          // Allow WASM files to load without strict CORP if they are assets
          if (event.request.url.endsWith('.wasm')) {
            newHeaders.set('Cross-Origin-Resource-Policy', 'cross-origin');
          } else {
            newHeaders.set('Cross-Origin-Resource-Policy', 'same-origin');
          }

          return new Response(response.body, {
            status: response.status,
            statusText: response.statusText,
            headers: newHeaders,
          });
        })
        .catch(e => console.error('SW fetch error:', e))
    );
  });
} else {
  // --- Client Side ---
  (function() {
    if (window.crossOriginIsolated) return;

    if (navigator.serviceWorker) {
      navigator.serviceWorker.register(window.document.currentScript.src, { scope: '/' })
        .then(reg => {
          reg.addEventListener('updatefound', () => window.location.reload());
          if (reg.active && !navigator.serviceWorker.controller) {
            window.location.reload();
          }
        });
    }
  })();
}
