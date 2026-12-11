// One connection pool to U0Learning, shared by every route.
// Settings come from the root .env file, the same file scripts/db.py reads.
import sql from 'mssql';
import dotenv from 'dotenv';

dotenv.config({ path: new URL('../../../.env', import.meta.url), quiet: true });

const SETTINGS = [
  { primary: 'DB_SERVER', legacy: 'BTL2_DB_SERVER' },
  { primary: 'DB_NAME', legacy: 'BTL2_DB_NAME' },
  { primary: 'DB_USER', legacy: 'BTL2_DB_USER' },
  { primary: 'DB_PASSWORD', legacy: 'BTL2_DB_PASSWORD' },
];

function getSetting(primary, legacy) {
  return process.env[primary] || process.env[legacy];
}

export function missingSettings() {
  return SETTINGS.filter(({ primary, legacy }) => !getSetting(primary, legacy)).map(({ primary }) => primary);
}

// DB_SERVER is written as sqlcmd expects it, for example "localhost,1433".
function hostAndPort(value) {
  const [host, port] = value.split(',');
  return { server: host.trim(), port: port ? Number(port) : 1433 };
}

function config() {
  return {
    ...hostAndPort(getSetting('DB_SERVER', 'BTL2_DB_SERVER')),
    database: getSetting('DB_NAME', 'BTL2_DB_NAME'),
    user: getSetting('DB_USER', 'BTL2_DB_USER'),
    password: getSetting('DB_PASSWORD', 'BTL2_DB_PASSWORD'),
    options: { encrypt: false, trustServerCertificate: true },
    pool: { max: 10, min: 0, idleTimeoutMillis: 30000 },
  };
}

let poolPromise = null;

// Connects on first use. A failed connection is forgotten, so the next request tries again
// once SQL Server is back, without restarting this server.
export function getPool() {
  if (!poolPromise) {
    const pool = new sql.ConnectionPool(config());
    // mssql emits 'error' on the pool when a connection fails outside a request. Without a
    // listener Node treats that event as an uncaught exception and stops the server; the request
    // that needed the connection still gets the error through its own promise.
    pool.on('error', (err) => console.error('Database pool error:', err.message));
    poolPromise = pool.connect().catch((err) => {
      poolPromise = null;
      throw err;
    });
  }
  return poolPromise;
}

export async function closePool() {
  if (poolPromise) {
    const pool = await poolPromise.catch(() => null);
    poolPromise = null;
    if (pool) await pool.close();
  }
}

export { sql };
