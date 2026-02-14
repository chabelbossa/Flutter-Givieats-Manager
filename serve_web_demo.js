const http = require('http');
const https = require('https');
const fs = require('fs');
const path = require('path');
const url = require('url');

const PORT = 5000;
const WEB_DIR = path.join(__dirname, 'build', 'web');
const API_TARGET = 'demo.admin.giveats.fr';

let storedToken = null;
let storedRefreshToken = null;
let tokenExpiry = 0;

function getApiEmail() {
  return (process.env.GIVEATS_API_EMAIL || '').trim();
}
function getApiPassword() {
  return (process.env.GIVEATS_API_PASSWORD || '').trim();
}

const MIME_TYPES = {
  '.html': 'text/html',
  '.js': 'application/javascript',
  '.css': 'text/css',
  '.json': 'application/json',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.gif': 'image/gif',
  '.svg': 'image/svg+xml',
  '.ico': 'image/x-icon',
  '.wasm': 'application/wasm',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
  '.woff': 'font/woff',
  '.woff2': 'font/woff2',
  '.map': 'application/json',
  '.bin': 'application/octet-stream',
};

function serverLogin() {
  return new Promise((resolve, reject) => {
    const API_EMAIL = getApiEmail();
    const API_PASSWORD = getApiPassword();
    if (!API_EMAIL || !API_PASSWORD) {
      console.log('[AUTH] No API credentials in environment, skipping server-side login');
      return resolve(null);
    }

    const postData = JSON.stringify({ email: API_EMAIL, password: API_PASSWORD });
    console.log(`[AUTH] Server-side login with ${API_EMAIL}...`);

    const options = {
      hostname: API_TARGET,
      port: 443,
      path: '/api/auth',
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Content-Length': Buffer.byteLength(postData),
      },
    };

    const req = https.request(options, (res) => {
      let body = '';
      res.on('data', chunk => body += chunk);
      res.on('end', () => {
        try {
          const data = JSON.parse(body);
          if (data.token) {
            storedToken = data.token;
            storedRefreshToken = data.refresh_token || null;
            tokenExpiry = Date.now() + 3500000;
            console.log(`[AUTH] Server login SUCCESS. Token: ${storedToken.substring(0, 30)}...`);
            resolve(storedToken);
          } else {
            console.log(`[AUTH] Server login failed: no token in response`);
            resolve(null);
          }
        } catch (e) {
          console.log(`[AUTH] Server login parse error: ${e.message}`);
          resolve(null);
        }
      });
    });

    req.on('error', (e) => {
      console.log(`[AUTH] Server login error: ${e.message}`);
      resolve(null);
    });

    req.write(postData);
    req.end();
  });
}

async function ensureToken() {
  if (storedToken && Date.now() < tokenExpiry) return storedToken;
  return serverLogin();
}

function proxyRequest(req, res, targetPath) {
  console.log(`[PROXY] ${req.method} ${targetPath}`);
  const parsedUrl = url.parse(req.url);
  const queryString = parsedUrl.search || '';

  let body = [];
  req.on('data', chunk => body.push(chunk));
  req.on('end', async () => {
    const bodyBuffer = Buffer.concat(body);

    await ensureToken();

    const proxyHeaders = { ...req.headers };
    delete proxyHeaders['host'];
    delete proxyHeaders['origin'];
    delete proxyHeaders['referer'];
    proxyHeaders['host'] = API_TARGET;

    if (storedToken && !proxyHeaders['authorization']) {
      proxyHeaders['authorization'] = 'Bearer ' + storedToken;
    }

    const options = {
      hostname: API_TARGET,
      port: 443,
      path: targetPath + queryString,
      method: req.method,
      headers: proxyHeaders,
    };

    if (bodyBuffer.length > 0) {
      options.headers['content-length'] = bodyBuffer.length;
    }

    const proxyReq = https.request(options, (proxyRes) => {
      let responseBody = [];
      proxyRes.on('data', chunk => responseBody.push(chunk));
      proxyRes.on('end', () => {
        const responseBuffer = Buffer.concat(responseBody);

        if (targetPath.includes('/login_check') || targetPath.includes('/api/login') || targetPath.includes('/api/auth') || targetPath.includes('/token/refresh')) {
          try {
            const jsonResponse = JSON.parse(responseBuffer.toString());
            if (jsonResponse.token || jsonResponse.access_token) {
              storedToken = jsonResponse.token || jsonResponse.access_token;
              tokenExpiry = Date.now() + 3500000;
              console.log(`[PROXY] Token captured from ${targetPath}`);
            }
            if (jsonResponse.refresh_token) {
              storedRefreshToken = jsonResponse.refresh_token;
            }
          } catch (e) {}
        }

        if (proxyRes.statusCode === 401 && storedToken) {
          console.log(`[PROXY] Got 401 on ${targetPath}, re-authenticating...`);
          storedToken = null;
          tokenExpiry = 0;
          serverLogin().then(() => {
            if (storedToken) {
              proxyHeaders['authorization'] = 'Bearer ' + storedToken;
              const retryReq = https.request({ ...options, headers: proxyHeaders }, (retryRes) => {
                let retryBody = [];
                retryRes.on('data', c => retryBody.push(c));
                retryRes.on('end', () => {
                  const retryBuffer = Buffer.concat(retryBody);
                  sendProxyResponse(res, retryRes, retryBuffer);
                });
              });
              retryReq.on('error', () => sendProxyResponse(res, proxyRes, responseBuffer));
              if (bodyBuffer.length > 0) retryReq.write(bodyBuffer);
              retryReq.end();
            } else {
              sendProxyResponse(res, proxyRes, responseBuffer);
            }
          });
          return;
        }

        sendProxyResponse(res, proxyRes, responseBuffer);
      });
    });

    proxyReq.on('error', (err) => {
      console.error('[PROXY] Error:', err.message);
      res.writeHead(502, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ error: 'Proxy error: ' + err.message }));
    });

    if (bodyBuffer.length > 0) {
      proxyReq.write(bodyBuffer);
    }
    proxyReq.end();
  });
}

function sendProxyResponse(res, proxyRes, responseBuffer) {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, PUT, PATCH, DELETE, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', '*');
  res.setHeader('Access-Control-Expose-Headers', '*');
  res.setHeader('Cache-Control', 'no-cache, no-store, must-revalidate');

  const responseHeaders = { ...proxyRes.headers };
  delete responseHeaders['access-control-allow-origin'];
  delete responseHeaders['access-control-allow-methods'];
  delete responseHeaders['access-control-allow-headers'];
  delete responseHeaders['transfer-encoding'];
  delete responseHeaders['content-length'];

  Object.keys(responseHeaders).forEach(key => {
    if (responseHeaders[key]) {
      try { res.setHeader(key, responseHeaders[key]); } catch(e) {}
    }
  });

  res.setHeader('Content-Length', responseBuffer.length);
  res.writeHead(proxyRes.statusCode);
  res.end(responseBuffer);
}

function serveIndexWithToken(res) {
  const indexPath = path.join(WEB_DIR, 'index.html');
  fs.readFile(indexPath, 'utf8', (err, html) => {
    if (err) {
      res.writeHead(500);
      res.end('Error loading index.html');
      return;
    }

    const injections = [];

    if (storedToken) {
      injections.push(`
    <script>
      (function() {
        window.localStorage.setItem('FlutterSecureStorage.giveats_auth', '${storedToken}');
        ${storedRefreshToken ? `window.localStorage.setItem('FlutterSecureStorage.giveats_refresh_token', '${storedRefreshToken}');` : ''}
        console.log('[AUTH] Server-injected token into localStorage (length: ${storedToken.length})');
      })();
    </script>`);
    }

    injections.push(`
    <script>
      (function() {
        var API_TARGET = 'https://${API_TARGET}';
        var PROXY_PREFIX = '/__proxy__';

        var origOpen = XMLHttpRequest.prototype.open;
        XMLHttpRequest.prototype.open = function(method, url, async, user, password) {
          if (typeof url === 'string' && url.startsWith(API_TARGET)) {
            url = PROXY_PREFIX + url.substring(API_TARGET.length);
          }
          return origOpen.call(this, method, url, async !== undefined ? async : true, user, password);
        };

        if (window.fetch) {
          var origFetch = window.fetch;
          window.fetch = function(input, init) {
            if (typeof input === 'string' && input.startsWith(API_TARGET)) {
              input = PROXY_PREFIX + input.substring(API_TARGET.length);
            } else if (input instanceof Request && input.url.startsWith(API_TARGET)) {
              input = new Request(PROXY_PREFIX + input.url.substring(API_TARGET.length), input);
            }
            return origFetch.call(this, input, init);
          };
        }

        console.log('[PROXY] API interceptor active: ' + API_TARGET + ' -> ' + PROXY_PREFIX);
      })();
    </script>`);

    injections.push(`
    <script>
      (function() {
        function guardNav() {
          if (window.location.hash === '' || window.location.hash === '#/') {
            if (window.localStorage.getItem('FlutterSecureStorage.giveats_auth')) {
              window.location.hash = '#/dashboard';
              console.log('[NAV] Redirected to dashboard');
            }
          }
        }
        var origPush = history.pushState;
        history.pushState = function() { origPush.apply(this, arguments); guardNav(); console.log('[NAV] pushState: ' + arguments[2]); };
        var origReplace = history.replaceState;
        history.replaceState = function() { origReplace.apply(this, arguments); guardNav(); console.log('[NAV] replaceState: ' + arguments[2]); };
        window.addEventListener('hashchange', guardNav);
        setTimeout(guardNav, 2000);
        setTimeout(guardNav, 5000);
        console.log('[NAV] Navigation guard active');
      })();
    </script>`);

    html = html.replace('<head>', '<head>' + injections.join('\n'));

    res.setHeader('Cache-Control', 'no-cache, no-store, must-revalidate');
    res.setHeader('Pragma', 'no-cache');
    res.setHeader('Expires', '0');
    res.setHeader('Access-Control-Allow-Origin', '*');
    res.writeHead(200, { 'Content-Type': 'text/html' });
    res.end(html);
  });
}

const server = http.createServer((req, res) => {
  if (req.method === 'OPTIONS') {
    res.setHeader('Access-Control-Allow-Origin', '*');
    res.setHeader('Access-Control-Allow-Methods', 'GET, POST, PUT, PATCH, DELETE, OPTIONS');
    res.setHeader('Access-Control-Allow-Headers', '*');
    res.setHeader('Access-Control-Max-Age', '86400');
    res.writeHead(204);
    res.end();
    return;
  }

  const parsedUrl = url.parse(req.url);
  let urlPath = parsedUrl.pathname;

  if (urlPath.startsWith('/__proxy__/')) {
    let targetPath = urlPath.replace('/__proxy__', '');
    if (targetPath === '/api/login_check' || targetPath === '/api/login') {
      targetPath = '/api/auth';
      console.log(`[PROXY] Rewriting ${urlPath} -> /api/auth`);
    }
    proxyRequest(req, res, targetPath);
    return;
  }

  if (urlPath === '/' || urlPath === '/index.html') {
    serveIndexWithToken(res);
    return;
  }

  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Cache-Control', 'no-cache, no-store, must-revalidate');

  const filePath = path.join(WEB_DIR, urlPath);
  const normalizedPath = path.normalize(filePath);
  if (!normalizedPath.startsWith(WEB_DIR)) {
    res.writeHead(403);
    res.end('Forbidden');
    return;
  }

  fs.stat(filePath, (err, stats) => {
    if (err || !stats.isFile()) {
      const ext = path.extname(urlPath).toLowerCase();
      if (ext && ext !== '.html') {
        res.writeHead(404, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ error: 'Not found: ' + urlPath }));
        return;
      }
      serveIndexWithToken(res);
      return;
    }

    const ext = path.extname(filePath).toLowerCase();
    const contentType = MIME_TYPES[ext] || 'application/octet-stream';

    const readStream = fs.createReadStream(filePath);
    res.writeHead(200, { 'Content-Type': contentType });
    readStream.pipe(res);
    readStream.on('error', () => {
      res.writeHead(500);
      res.end('Internal Server Error');
    });
  });
});

async function startServer() {
  console.log('[STARTUP] Pre-authenticating with API...');
  await serverLogin();

  server.listen(PORT, '0.0.0.0', () => {
    console.log(`Giveats Manager Web Demo serving at http://0.0.0.0:${PORT}`);
    console.log(`Serving files from: ${WEB_DIR}`);
    console.log(`API proxy: /__proxy__/* -> https://${API_TARGET}/*`);
    console.log(`Token: ${storedToken ? 'Available (' + storedToken.length + ' chars)' : 'Not available'}`);
    console.log(`Auto-login: ${storedToken ? 'YES - app will start on Dashboard' : 'NO - manual login required'}`);
  });

  setInterval(async () => {
    if (!storedToken || Date.now() > tokenExpiry - 300000) {
      console.log('[AUTH] Token expiring soon, refreshing...');
      await serverLogin();
    }
  }, 300000);
}

startServer();
