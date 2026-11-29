// Calls the Express API through the /api proxy of Vite. A response that is not 2xx becomes an
// ApiError that carries code and message from the server body { code, message } (spec 9.6).

export class ApiError extends Error {
  constructor(status, code, message) {
    super(message);
    this.name = 'ApiError';
    this.status = status;
    this.code = code;
  }
}

// api('/lookups/categories'), api('/courses', { query: { level: 'Beginner' } }),
// api('/courses/8', { method: 'DELETE', query: { actorId: 5 } }), api('/courses', { method: 'POST', body })
export async function api(path, { method = 'GET', query, body } = {}) {
  const url = new URL(`/api${path}`, window.location.origin);
  for (const [name, value] of Object.entries(query ?? {})) {
    if (value !== undefined && value !== null && value !== '') url.searchParams.set(name, value);
  }

  let response;
  try {
    response = await fetch(url, {
      method,
      headers: body === undefined ? undefined : { 'Content-Type': 'application/json' },
      body: body === undefined ? undefined : JSON.stringify(body),
    });
  } catch {
    throw new ApiError(0, 'NETWORK', 'Cannot reach the API server. Check that it is running on port 3001.');
  }

  const text = await response.text();
  let data = null;
  try {
    data = text ? JSON.parse(text) : null;
  } catch {
    data = null;
  }

  if (!response.ok) {
    // The Vite proxy answers with an empty body when the API server is down.
    if (data?.message) throw new ApiError(response.status, data.code, data.message);
    throw new ApiError(response.status, 'NO_API',
      `The API server did not answer (HTTP ${response.status}). Check that it is running on port 3001.`);
  }
  return data;
}
