// The Express app without the listening socket, so tests can build it on their own.
import express from 'express';
import { getPool } from './db.js';
import { HttpError, toHttpError } from './errors.js';
import { wallClockDates } from './json.js';
import { courses } from './routes/courses.js';
import { lookups } from './routes/lookups.js';
import { statistics } from './routes/statistics.js';

export function createApp() {
  const app = express();
  app.set('json replacer', wallClockDates);
  app.use(express.json());

  app.get('/api/health', async (req, res) => {
    const pool = await getPool();
    await pool.request().query('SELECT 1 AS ok;');
    res.json({ status: 'ok' });
  });

  app.use('/api/lookups', lookups);
  app.use('/api/courses', courses);
  app.use('/api', statistics);

  app.use('/api', (req, res) => {
    throw new HttpError(404, 'NOT_FOUND', `No API route for ${req.method} ${req.originalUrl}.`);
  });

  // Express 5 sends errors of async handlers here too. Only 5xx details go to the server log.
  app.use((err, req, res, next) => {
    const { status, body } = toHttpError(err);
    if (status >= 500) console.error(`${req.method} ${req.originalUrl}:`, err);
    res.status(status).json(body);
  });

  return app;
}
