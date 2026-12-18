import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import { haversineKm, travelTimes } from '../src/services/geo.js';
import { combine, recommend } from '../src/services/recommendation.js';

const offers = [
  { shopId: 1, distanceKm: 0.2, stock: 2, price: 375 },  // tout près, pas assez
  { shopId: 2, distanceKm: 0.9, stock: 12, price: 325 }, // un peu plus loin, assez
  { shopId: 3, distanceKm: 2.6, stock: 60, price: 300 }, // loin, beaucoup
];

describe('recommend', () => {
  it('recommande le plus proche qui a assez de stock, pas le plus proche tout court', () => {
    const { recommended, results, combination } = recommend(offers, 5);
    assert.equal(recommended.shopId, 2);
    assert.deepEqual(results.map((r) => r.shopId), [2, 3, 1]);
    assert.equal(results[2].missing, 3);
    assert.equal(recommended.totalPrice, 5 * 325);
    assert.equal(combination, null);
  });

  it('prend le moins cher à distance égale', () => {
    const { recommended } = recommend([
      { shopId: 1, distanceKm: 1, stock: 10, price: 400 },
      { shopId: 2, distanceKm: 1, stock: 10, price: 350 },
    ], 3);
    assert.equal(recommended.shopId, 2);
  });

  it('propose une combinaison quand aucun commerce ne suffit seul', () => {
    const { recommended, combination } = recommend(offers, 70);
    assert.equal(recommended, null);
    assert.deepEqual(combination.parts.map((p) => [p.shopId, p.take]), [[1, 2], [2, 12], [3, 56]]);
    assert.equal(combination.maxDistanceKm, 2.6);
  });

  it('ne propose rien quand le stock total ne suffit pas', () => {
    const { recommended, combination } = recommend(offers, 1000);
    assert.equal(recommended, null);
    assert.equal(combination, null);
  });

  it('gère une liste vide', () => {
    assert.deepEqual(recommend([], 3), { recommended: null, results: [], combination: null });
    assert.equal(combine([], 3), null);
  });
});

describe('geo', () => {
  it('calcule une distance réaliste à Cotonou', () => {
    // Étoile Rouge → Marché Dantokpa : environ 2,5 km.
    const d = haversineKm(6.3727, 2.4088, 6.3712, 2.4318);
    assert.ok(d > 2.3 && d < 2.7, `distance ${d}`);
  });

  it('estime des temps de trajet à pied et à moto', () => {
    const { walkMinutes, motoMinutes } = travelTimes(1);
    assert.equal(walkMinutes, 16);
    assert.equal(motoMinutes, 4);
  });
});
