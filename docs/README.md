# Docs — rapport du projet

- [`Rapport-Localisation-Marche.pdf`](Rapport-Localisation-Marche.pdf) : contexte, analyse des
  besoins, diagrammes UML (cas d'utilisation, classes, données, activité, séquences),
  fonctionnement de l'API, captures de l'application, installation.
- Source : [`rapport/rapport.html`](rapport/rapport.html) (diagrammes en Mermaid) et
  [`images/`](images/) (captures d'écran).

## Régénérer le PDF

Prérequis : Node.js et Firefox.

```bash
npm install
npm run build        # FIREFOX_PATH=/chemin/vers/firefox si besoin
```
