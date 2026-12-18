# Back — API REST (Node.js, Express, MySQL)

## Installation

```bash
cp .env.example .env     # adapter DB_USER / DB_PASSWORD (XAMPP : root sans mot de passe)
npm install
npm run db:init          # schéma + données de démonstration (Cotonou)
npm start                # API sur http://localhost:3000
```

- Documentation interactive (Swagger) : <http://localhost:3000/api-docs>
- Spécification OpenAPI : [`openapi.yaml`](openapi.yaml)
- Schéma SQL : [`database/schema.sql`](database/schema.sql)

## Routes

| Méthode | Route | Rôle | Accès |
|---------|-------|------|-------|
| GET | `/api/health` | État de l'API et de la base | Public |
| GET | `/api/categories` | Catégories | Public |
| GET | `/api/products?q=&categoryId=` | Catalogue | Public |
| GET | `/api/products/:id` | Détail d'un produit | Public |
| GET | `/api/shops?lat=&lng=&type=` | Commerces triés par distance | Public |
| GET | `/api/shops/:id?lat=&lng=` | Fiche et stock d'un commerce | Public |
| GET | `/api/search?productId=&quantity=&lat=&lng=&radiusKm=` | **Recherche et recommandation** | Public |
| POST | `/api/auth/login` | Connexion → jeton JWT | Public |
| GET | `/api/auth/me` | Utilisateur connecté | JWT |
| GET | `/api/merchant/shops` | Commerces gérés | JWT |
| GET | `/api/merchant/shops/:shopId/stocks` | Stock d'un commerce géré | JWT |
| PUT | `/api/merchant/shops/:shopId/stocks/:productId` | Créer / modifier quantité et prix | JWT + propriétaire |
| DELETE | `/api/merchant/shops/:shopId/stocks/:productId` | Retirer un produit | JWT + propriétaire |
| GET | `/api/merchant/stats` | Produits les plus recherchés | JWT |

Erreurs : `{ "error": { "code": "BAD_REQUEST", "message": "…" } }` (400, 401, 403, 404, 503).

## Organisation

```
src/
  server.js                  démarrage
  app.js                     CORS, JSON, Swagger, format d'erreur
  routes/                    catalog, shops, search, auth, merchant
  services/geo.js            distance haversine, temps de trajet
  services/recommendation.js règle de recommandation et combinaison
  middleware/auth.js         jetons JWT
database/                    schema.sql, données de démo, init.js
test/                        node:test (unitaires + API sur une base de test)
```

## Tests

```bash
npm test
```

Les tests d'API créent et remplissent la base `localisation_marche_test` (l'utilisateur MySQL
doit avoir le droit de créer une base).
