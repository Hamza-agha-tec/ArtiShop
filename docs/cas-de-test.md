# Activité 2 · Cas de test d'ArtiShop

## Règles données par le PO

- **Quantité** : de 1 au stock (Tajine décoré de Safi : 250 MAD, stock 12)
- **Livraison** selon la ville (Rabat : 35 MAD), **offerte dès 1 000 MAD après remise**
- **RAMADAN20** retire 20 %

## Analyse : partitions et valeurs limites

| Règle | Partitions invalides | Partition valide | Valeurs limites |
|---|---|---|---|
| Quantité (tajine, stock 12) | `< 1`, `> 12`, non entier, non numérique | `1 … 12` | **0 / 1** et **12 / 13** |
| Ville | ville non desservie, ville absente | ville desservie (Rabat) | — |
| Livraison offerte | — | total après remise `< 1 000` → payante ; `≥ 1 000` → offerte | **750 / 1 000** (pas de 250 MAD), et le seuil calculé **après** remise |
| Code promo | code inconnu | aucun code, `RAMADAN20` | — |

## Tableau des cas de test

Produit utilisé : **Tajine décoré de Safi** (`productId: 1`, 250 MAD, stock 12). Panier vide au départ, sauf indication contraire.

| ID | Objectif | Technique | Données | Résultat attendu |
|---|---|---|---|---|
| CT-01 | Accepter la quantité minimale | Limite basse valide | Ajout tajine, quantité **1** | `201`, panier : 1 tajine, total **250 MAD** |
| CT-02 | Accepter une quantité égale au stock | Limite haute valide | Ajout tajine, quantité **12** | `201`, panier : 12 tajines, total **3 000 MAD** |
| CT-03 | Refuser une quantité nulle | Limite basse invalide | Ajout tajine, quantité **0** | `400` « La quantité doit être un entier positif », panier inchangé (vide) |
| CT-04 | Refuser une quantité supérieure au stock | Limite haute invalide | Ajout tajine, quantité **13** | `400` « Stock insuffisant », panier inchangé (vide) |
| CT-05 | Refuser une quantité non entière ou non numérique | Partition invalide | Ajout tajine, quantité **2.5**, puis **"abc"** | `400` dans les deux cas, panier inchangé |
| CT-06 | Refuser un ajout dont le cumul dépasse le stock | Limite haute invalide (cumul) | Panier : 10 tajines ; ajout de **3** (10 + 3 = 13) | `400` « Stock insuffisant », le panier garde 10 tajines |
| CT-07 | Appliquer les frais d'une ville desservie | Partition valide | Ville **Rabat** | `200`, frais = **35 MAD** |
| CT-08 | Refuser une ville non desservie | Partition invalide | Ville **Tombouctou**, puis sans paramètre `city` | `404` « Ville non desservie » |
| CT-09 | Faire payer la livraison sous le seuil | Juste sous la limite | 3 tajines (**750 MAD**), Rabat, sans code | Livraison **35 MAD**, total **785 MAD** |
| CT-10 | Offrir la livraison au seuil exact | Limite exacte (« dès ») | 4 tajines (**1 000 MAD**), Rabat, sans code | Livraison **0 MAD**, total **1 000 MAD** |
| CT-11 | Appliquer la remise RAMADAN20 | Partition valide | 2 tajines (500 MAD), code **RAMADAN20**, Rabat | Remise **100 MAD**, sous-total 400, livraison 35, total **435 MAD** |
| CT-12 | Refuser un code promo inconnu | Partition invalide | 2 tajines (500 MAD), code **RAMADAN10**, Rabat | Code refusé, aucune remise, total **535 MAD** (500 + 35) |
| CT-13 | Calculer le seuil **après** remise (sous le seuil) | Limite : 1 000 avant remise mais 800 après | 4 tajines (1 000 MAD), **RAMADAN20**, Rabat | Sous-total **800 MAD**, livraison **35 MAD** (pas offerte), total **835 MAD** |
| CT-14 | Calculer le seuil **après** remise (seuil exact) | Limite exacte après remise | 5 tajines (1 250 MAD), **RAMADAN20**, Rabat | Sous-total **1 000 MAD**, livraison **0 MAD**, total **1 000 MAD** |

## Pour l'automatisation (bloc 4)

- **CT-01 à CT-06** : automatisables tout de suite avec `POST /api/cart` (même style que `test/app.test.js`).
- **CT-07, CT-08** : automatisables avec `GET /api/delivery?city=...`, une fois `src/data/delivery.js` ajouté au dépôt.
- **CT-09 à CT-14** : il faudra un endpoint qui calcule le total de la commande (sous-total, remise, livraison). Il n'existe pas encore.

## Questions à poser au PO

1. Le code promo est-il sensible à la casse (`ramadan20` est-il accepté) ?
2. La ville est-elle sensible à la casse (`rabat`, `RABAT`) ?
3. Que doit renvoyer l'API pour un code inconnu : une erreur (`400`) ou un total sans remise ?
