const EARTH_RADIUS_KM = 6371;

/** Distance à vol d'oiseau entre deux points GPS (formule de haversine), en km. */
export function haversineKm(lat1, lng1, lat2, lng2) {
  const rad = (deg) => (deg * Math.PI) / 180;
  const dLat = rad(lat2 - lat1);
  const dLng = rad(lng2 - lng1);
  const a = Math.sin(dLat / 2) ** 2
    + Math.cos(rad(lat1)) * Math.cos(rad(lat2)) * Math.sin(dLng / 2) ** 2;
  return 2 * EARTH_RADIUS_KM * Math.asin(Math.sqrt(a));
}

// En ville, le trajet réel est plus long que la ligne droite.
const DETOUR_FACTOR = 1.3;
const WALK_KMH = 5;
const MOTO_KMH = 20; // zémidjan / voiture en circulation urbaine

/** Temps de trajet estimés (minutes) à pied et à moto pour une distance à vol d'oiseau. */
export function travelTimes(distanceKm) {
  const road = distanceKm * DETOUR_FACTOR;
  return {
    walkMinutes: Math.max(1, Math.round((road / WALK_KMH) * 60)),
    motoMinutes: Math.max(1, Math.round((road / MOTO_KMH) * 60)),
  };
}

export const round = (value, digits = 2) => Number(value.toFixed(digits));
