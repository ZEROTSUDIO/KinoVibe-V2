import { defineConfig, loadEnv } from 'vite';
import { resolve } from 'path';

export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '');

  return {
    root: './',
    publicDir: 'public',
    build: {
      outDir: 'dist',
      rollupOptions: {
        input: {
          main: resolve(__dirname, 'index.html'),
          login: resolve(__dirname, 'login.html'),
          add: resolve(__dirname, 'add.html'),
          library: resolve(__dirname, 'library.html'),
          collection: resolve(__dirname, 'collection.html'),
          view: resolve(__dirname, 'view.html'),
          community: resolve(__dirname, 'community.html'),
          profile: resolve(__dirname, 'profile.html')
        }
      }
    },
    plugins: [
      {
        name: 'tmdb-dev-api-proxy',
        configureServer(server) {
          server.middlewares.use(async (req, res, next) => {
            const url = new URL(req.url, `http://${req.headers.host}`);

            if (url.pathname === '/api/tmdb/search') {
              const query = url.searchParams.get('query');
              const page = url.searchParams.get('page') || 1;
              const apiKey = env.TMDB_API_KEY || process.env.TMDB_API_KEY;

              if (!query || query.trim().length < 2) {
                res.setHeader('Content-Type', 'application/json');
                res.end(JSON.stringify({ results: [] }));
                return;
              }

              if (!apiKey) {
                res.statusCode = 500;
                res.setHeader('Content-Type', 'application/json');
                res.end(JSON.stringify({ error: 'TMDB_API_KEY not configured in .env' }));
                return;
              }

              try {
                const tmdbUrl = `https://api.themoviedb.org/3/search/movie?api_key=${encodeURIComponent(apiKey.trim())}&query=${encodeURIComponent(query.trim())}&include_adult=false&language=en-US&page=${page}`;
                const tmdbRes = await fetch(tmdbUrl);
                const data = await tmdbRes.json();
                res.setHeader('Content-Type', 'application/json');
                if (!tmdbRes.ok) {
                  res.statusCode = tmdbRes.status;
                  res.end(JSON.stringify({ error: data.status_message || `TMDB error (${tmdbRes.status})` }));
                  return;
                }
                res.end(JSON.stringify(data));
              } catch (err) {
                res.statusCode = 500;
                res.setHeader('Content-Type', 'application/json');
                res.end(JSON.stringify({ error: err.message }));
              }
              return;
            }

            if (url.pathname === '/api/tmdb/details') {
              const id = url.searchParams.get('id');
              const apiKey = env.TMDB_API_KEY || process.env.TMDB_API_KEY;

              if (!id) {
                res.statusCode = 400;
                res.setHeader('Content-Type', 'application/json');
                res.end(JSON.stringify({ error: 'Movie ID required' }));
                return;
              }

              if (!apiKey) {
                res.statusCode = 500;
                res.setHeader('Content-Type', 'application/json');
                res.end(JSON.stringify({ error: 'TMDB_API_KEY not configured in .env' }));
                return;
              }

              try {
                const tmdbUrl = `https://api.themoviedb.org/3/movie/${encodeURIComponent(id)}?api_key=${encodeURIComponent(apiKey.trim())}&language=en-US`;
                const tmdbRes = await fetch(tmdbUrl);
                const data = await tmdbRes.json();
                res.setHeader('Content-Type', 'application/json');
                if (!tmdbRes.ok) {
                  res.statusCode = tmdbRes.status;
                  res.end(JSON.stringify({ error: data.status_message || `TMDB error (${tmdbRes.status})` }));
                  return;
                }
                res.end(JSON.stringify(data));
              } catch (err) {
                res.statusCode = 500;
                res.setHeader('Content-Type', 'application/json');
                res.end(JSON.stringify({ error: err.message }));
              }
              return;
            }

            if (url.pathname === '/api/health') {
              res.setHeader('Content-Type', 'application/json');
              res.end(JSON.stringify({ status: 'ok', dev: true, version: '2.0.0-alpha.1' }));
              return;
            }

            next();
          });
        }
      }
    ]
  };
});
