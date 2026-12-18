/**
 * Cœur métier : choisir le commerce le plus approprié.
 *
 * Règle : parmi les commerces qui ont le produit en quantité SUFFISANTE,
 * on recommande le plus proche (à égalité de distance, le moins cher).
 * Un commerce plus proche mais sans assez de stock n'est jamais recommandé.
 *
 * Si aucun commerce ne couvre seul la quantité, on propose une combinaison :
 * les commerces les plus proches, jusqu'à atteindre la quantité demandée.
 */

/**
 * @param {Array<{shopId:number, distanceKm:number, stock:number, price:number}>} offers
 * @param {number} quantity quantité demandée (> 0)
 */
export function recommend(offers, quantity) {
  const byDistance = (a, b) => a.distanceKm - b.distanceKm || a.price - b.price;

  const results = offers.map((o) => ({
    ...o,
    sufficient: o.stock >= quantity,
    missing: Math.max(0, quantity - o.stock),
    totalPrice: o.price * quantity,
  }));

  const sufficient = results.filter((r) => r.sufficient).sort(byDistance);
  const insufficient = results.filter((r) => !r.sufficient).sort(byDistance);
  const recommended = sufficient[0] ?? null;

  return {
    recommended,
    // Les commerces qui suffisent d'abord, puis les autres ; chacun trié par distance.
    results: [...sufficient, ...insufficient],
    combination: recommended ? null : combine(insufficient, quantity),
  };
}

/** Combinaison gloutonne des commerces les plus proches ; null si le stock total ne suffit pas. */
export function combine(offers, quantity) {
  const total = offers.reduce((sum, o) => sum + o.stock, 0);
  if (total < quantity || quantity <= 0) return null;

  const parts = [];
  let remaining = quantity;
  for (const o of [...offers].sort((a, b) => a.distanceKm - b.distanceKm)) {
    if (remaining === 0) break;
    if (o.stock === 0) continue;
    const take = Math.min(o.stock, remaining);
    parts.push({ shopId: o.shopId, take, price: o.price, subtotal: take * o.price });
    remaining -= take;
  }
  return {
    parts,
    totalPrice: parts.reduce((s, p) => s + p.subtotal, 0),
    maxDistanceKm: Math.max(...parts.map((p) => offers.find((o) => o.shopId === p.shopId).distanceKm)),
  };
}
