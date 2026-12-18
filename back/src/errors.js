export class HttpError extends Error {
  constructor(status, code, message) {
    super(message);
    this.status = status;
    this.code = code;
  }
}

export const badRequest = (message) => new HttpError(400, 'BAD_REQUEST', message);
export const notFound = (message) => new HttpError(404, 'NOT_FOUND', message);
export const unauthorized = (message) => new HttpError(401, 'UNAUTHORIZED', message);
export const forbidden = (message) => new HttpError(403, 'FORBIDDEN', message);

/** Lit un nombre obligatoire ou facultatif et vérifie ses bornes. */
export function number(value, name, { required = true, min = -Infinity, max = Infinity, integer = false } = {}) {
  if (value === undefined || value === null || value === '') {
    if (required) throw badRequest(`Le paramètre « ${name} » est obligatoire.`);
    return undefined;
  }
  const n = Number(value);
  if (!Number.isFinite(n) || (integer && !Number.isInteger(n))) {
    throw badRequest(`Le paramètre « ${name} » doit être un nombre${integer ? ' entier' : ''}.`);
  }
  if (n < min || n > max) {
    throw badRequest(`Le paramètre « ${name} » doit être compris entre ${min} et ${max}.`);
  }
  return n;
}

/** Lit une position GPS (lat/lng) obligatoire ou facultative. */
export function position(query, { required = true } = {}) {
  const lat = number(query.lat, 'lat', { required, min: -90, max: 90 });
  const lng = number(query.lng, 'lng', { required, min: -180, max: 180 });
  if (lat === undefined || lng === undefined) return null;
  return { lat, lng };
}
