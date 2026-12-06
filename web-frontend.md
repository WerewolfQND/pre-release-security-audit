# Web frontend, web apps and browser games

- **XSS sinks with dynamic data:** `innerHTML`, `outerHTML`, `insertAdjacentHTML`, `document.write`, `dangerouslySetInnerHTML`, `v-html`, Angular `bypassSecurityTrust*`, jQuery `.html()`. Static literals are fine; `textContent` is safe.
- **URL and navigation sinks:** `location`, `href`/`src` built from input (`javascript:` URLs), open redirects, reading `location.hash` or query parameters into the DOM.
- **Dynamic code:** `eval`, `new Function`, string `setTimeout`/`setInterval`.
- **Messaging:** `postMessage` without origin checks on both sending and receiving sides.
- **Third-party code:** scripts, fonts and styles from CDNs without Subresource Integrity; analytics and ad SDKs and what data they collect.
- **Content-Security-Policy:**
  - prefer a strict nonce- or hash-based policy;
  - a `<meta>` CSP cannot set `frame-ancestors`, `sandbox` or `report-uri`, which need HTTP headers;
  - script hashes change with any edit and with line endings (CRLF vs LF after git checkout), so recompute them for the file that is actually served, or choose a nonce or `'unsafe-inline'` with a stated reason.
- **Storage:** tokens or personal data in `localStorage`/`sessionStorage`/IndexedDB; cookies without `Secure`, `HttpOnly` and `SameSite`.
- **Requests:** CSRF protection for state-changing requests; CORS assumptions; plain HTTP endpoints.
- **Build output:** source maps in production, secrets exposed through client environment variables (`NEXT_PUBLIC_*`, `VITE_*`, `REACT_APP_*`), debug flags, verbose error overlays.
- **Service workers:** scope, caching of authenticated responses, update strategy.
- **Dependencies:** audit lockfiles (`npm audit`, `osv-scanner`); flag abandoned packages and install scripts.
- **Browser games:**
  - everything in the client is under the player's control;
  - cheats and global state are a design matter for offline single-player games;
  - they become a security matter once scores, progress, purchases or multiplayer go online, and then validation must happen on the server.
