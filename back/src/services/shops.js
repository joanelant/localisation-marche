import { haversineKm, round, travelTimes } from './geo.js';

/** Transforme une ligne SQL `shops` en objet JSON, avec distance si une origine est fournie. */
export function toShop(row, origin = null) {
  const shop = {
    id: row.id,
    name: row.name,
    type: row.type,
    address: row.address,
    district: row.district,
    latitude: Number(row.latitude),
    longitude: Number(row.longitude),
    phone: row.phone,
    openingHours: row.opening_hours,
  };
  if (origin) {
    const distanceKm = haversineKm(origin.lat, origin.lng, shop.latitude, shop.longitude);
    Object.assign(shop, { distanceKm: round(distanceKm), ...travelTimes(distanceKm) });
  }
  return shop;
}

export const SHOP_COLUMNS = 's.id, s.name, s.type, s.address, s.district, s.latitude, s.longitude, s.phone, s.opening_hours';
