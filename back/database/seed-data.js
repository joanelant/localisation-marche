// Données de démonstration — Cotonou (Bénin).
// Les marchés existent réellement ; leurs coordonnées sont approximatives.
// Les supermarchés, les commerçants, les stocks et les prix sont FICTIFS.

/** Position de démonstration : carrefour de l'Étoile Rouge. */
export const DEMO_POSITION = { latitude: 6.3727, longitude: 2.4088 };

export const categories = [
  'Conserves',
  'Céréales et farines',
  'Huiles',
  'Fruits et légumes',
  'Poissons et viandes',
  'Boissons',
  'Hygiène et entretien',
];

// [nom, unité, catégorie, prix de base en FCFA]
export const products = [
  ['Boîte de sardines', 'boîte', 'Conserves', 350],
  ['Concentré de tomate (70 g)', 'boîte', 'Conserves', 150],
  ['Lait concentré sucré', 'boîte', 'Conserves', 600],
  ['Riz parfumé (sac de 5 kg)', 'sac', 'Céréales et farines', 4500],
  ['Maïs grain', 'kg', 'Céréales et farines', 350],
  ['Gari', 'kg', 'Céréales et farines', 500],
  ['Farine de blé', 'kg', 'Céréales et farines', 700],
  ['Spaghetti (500 g)', 'paquet', 'Céréales et farines', 450],
  ["Huile d'arachide (1 L)", 'bouteille', 'Huiles', 1300],
  ['Huile rouge (1 L)', 'bouteille', 'Huiles', 1000],
  ['Tomates fraîches', 'kg', 'Fruits et légumes', 800],
  ['Oignons', 'kg', 'Fruits et légumes', 600],
  ['Igname', 'tubercule', 'Fruits et légumes', 1200],
  ['Piment frais', 'tas', 'Fruits et légumes', 200],
  ['Poisson fumé', 'pièce', 'Poissons et viandes', 1500],
  ['Poulet congelé', 'kg', 'Poissons et viandes', 2500],
  ['Eau minérale (1,5 L)', 'bouteille', 'Boissons', 400],
  ['Jus de bissap (1 L)', 'bouteille', 'Boissons', 700],
  ['Savon de ménage', 'morceau', 'Hygiène et entretien', 250],
  ['Lessive en poudre (500 g)', 'sachet', 'Hygiène et entretien', 800],
];

// Comptes de démonstration (mots de passe de test, à ne pas réutiliser).
export const users = [
  { key: 'admin', name: 'Administrateur', email: 'admin@marche.bj', password: 'admin123', role: 'admin' },
  { key: 'etoile', name: 'Afi Houngbédji', email: 'etoile@marche.bj', password: 'marchand123', role: 'merchant' },
  { key: 'dantokpa', name: 'Rachidatou Sanni', email: 'dantokpa@marche.bj', password: 'marchand123', role: 'merchant' },
  { key: 'gbegamey', name: 'Codjo Adjovi', email: 'gbegamey@marche.bj', password: 'marchand123', role: 'merchant' },
];

// [nom, type, adresse, quartier, latitude, longitude, téléphone, horaires, propriétaire]
export const shops = [
  ['Marché Dantokpa', 'marche', 'Boulevard Saint-Michel, bord de la lagune', 'Dantokpa', 6.3712, 2.4318, '+229 01 00 00 01', '06:00 - 19:00', 'dantokpa'],
  ['Marché Ganhi', 'marche', 'Avenue Clozel', 'Ganhi', 6.3566, 2.4273, null, '07:00 - 18:00', null],
  ['Marché Saint-Michel', 'marche', 'Rue du marché Saint-Michel', 'Saint-Michel', 6.3657, 2.4160, null, '06:30 - 19:00', null],
  ['Marché Gbégamey', 'marche', 'Rue de Gbégamey', 'Gbégamey', 6.3640, 2.4015, '+229 01 00 00 04', '06:00 - 18:30', 'gbegamey'],
  ['Marché de Cadjèhoun', 'marche', 'Boulevard de la Marina', 'Cadjèhoun', 6.3555, 2.3880, null, '06:30 - 18:00', null],
  ['Marché Vêdoko', 'marche', 'Carrefour Vêdoko', 'Vêdoko', 6.3880, 2.4005, null, '06:00 - 19:00', null],
  ['Marché de Fidjrossè', 'marche', 'Route des Pêches', 'Fidjrossè', 6.3590, 2.3440, null, '06:00 - 18:00', null],
  ['Marché PK3', 'marche', 'Route de Porto-Novo, PK3', 'Akpakpa', 6.3640, 2.4560, null, '06:00 - 19:00', null],
  ['Supermarché Étoile', 'supermarche', "Carrefour de l'Étoile Rouge", 'Étoile Rouge', 6.3735, 2.4072, '+229 01 00 00 09', '08:00 - 21:00', 'etoile'],
  ['Supermarché Haie Vive Express', 'supermarche', 'Rue de la Haie Vive', 'Haie Vive', 6.3580, 2.3830, '+229 01 00 00 10', '08:00 - 22:00', null],
  ['Supermarché Le Panier', 'supermarche', 'Carrefour Zogbo', 'Zogbo', 6.3870, 2.3900, '+229 01 00 00 11', '08:00 - 21:00', null],
  ['Supermarché Bon Prix', 'supermarche', 'Avenue Pape Jean-Paul II', 'Akpakpa', 6.3690, 2.4470, '+229 01 00 00 12', '08:00 - 21:00', null],
  ['Supermarché Les Cocotiers', 'supermarche', 'Rue des Cocotiers', 'Les Cocotiers', 6.3540, 2.3930, '+229 01 00 00 13', '08:30 - 21:30', null],
  ['Supermarché Fifadji', 'supermarche', 'Carrefour Fifadji', 'Fifadji', 6.3990, 2.3850, '+229 01 00 00 14', '08:00 - 21:00', null],
];

// Stocks imposés pour le scénario de démonstration « 5 boîtes de sardines »
// depuis l'Étoile Rouge : le plus proche n'en a que 2, le recommandé est un peu plus loin.
export const forcedStocks = {
  'Boîte de sardines': {
    'Supermarché Étoile': 2,
    'Marché Saint-Michel': 4,
    'Marché Gbégamey': 12,
    'Marché Dantokpa': 60,
    'Supermarché Le Panier': 0,
  },
};

/** Générateur pseudo-aléatoire déterministe (mêmes stocks à chaque initialisation). */
export function seededRandom(seed = 42) {
  let s = seed >>> 0;
  return () => {
    s = (s * 1664525 + 1013904223) >>> 0;
    return s / 2 ** 32;
  };
}
