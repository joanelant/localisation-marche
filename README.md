# Marché Proche — localisation de marché moderne et supermarché

Application mobile qui indique, à partir de la position de l'utilisateur, le marché ou
supermarché **le plus approprié** qui dispose du produit souhaité **en quantité suffisante**,
même s'il est un peu plus loin que d'autres. Données de démonstration : Cotonou (Bénin).

> Le bon produit, au bon endroit, en toute simplicité !

## Contenu du dépôt

| Dossier | Contenu |
|---------|---------|
| [`front/`](front/) | Application mobile **Flutter** : recherche, carte OpenStreetMap, fiche commerce, espace commerçant |
| [`back/`](back/)   | **API REST Node.js / Express + MySQL**, documentée avec Swagger |
| [`docs/`](docs/)   | **Rapport PDF** : contexte, analyse, diagrammes UML, fonctionnement de l'API |

📄 Rapport : [`docs/Rapport-Localisation-Marche.pdf`](docs/Rapport-Localisation-Marche.pdf)

## Démarrage rapide

Prérequis : Node.js ≥ 20, MySQL ou MariaDB (XAMPP convient), Flutter ≥ 3.41.

```bash
# 1. API
cd back
cp .env.example .env        # utilisateur root sans mot de passe par défaut (XAMPP)
npm install
npm run db:init             # crée la base + données de démonstration
npm start                   # http://localhost:3000/api-docs

# 2. Application (dans un autre terminal)
cd front
flutter pub get
flutter run                 # émulateur Android : l'API est jointe via 10.0.2.2:3000
```

Sur un téléphone réel : `flutter run --dart-define=API_URL=http://<IP-du-PC>:3000`
(ou changez l'adresse dans l'écran Paramètres de l'application).

## Règle de recommandation

Parmi les commerces dont le stock **couvre la quantité demandée**, l'API recommande le plus
proche (à égalité, le moins cher). Exemple : pour 5 boîtes de sardines depuis l'Étoile Rouge,
le Supermarché Étoile (200 m, 2 boîtes) n'est pas retenu ; le Marché Gbégamey (1,3 km,
12 boîtes) est recommandé. Si aucun commerce ne suffit seul, l'API propose une combinaison.

## Tests

```bash
cd back && npm test         # 18 tests (règle de recommandation + API sur une base de test)
cd front && flutter test    # 6 tests (formatage, JSON, parcours recherche et commerçant)
```

## Comptes de démonstration

| E-mail | Mot de passe | Commerce |
|--------|--------------|----------|
| etoile@marche.bj | marchand123 | Supermarché Étoile |
| gbegamey@marche.bj | marchand123 | Marché Gbégamey |
| admin@marche.bj | admin123 | Tous |

## Membres du groupe

| Nom et prénoms | Rôle |
|----------------|------|
| ANATO Joanel | _à compléter_ |
| _à compléter_ | _à compléter_ |
