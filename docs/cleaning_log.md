# Journal de nettoyage

Les tables brutes ne sont jamais modifiées. Le script `src/clean_data.py` crée des tables `_clean`.

| Table | Problème constaté | Décision | Justification |
| --- | --- | --- | --- |
| district | Colonnes nommées A1 à A16 | Renommées (district_id, salaire_moyen, etc.) | Rendre la table lisible |
| district | `?` dans A12 et A15 (district 69), colonnes lues en texte | Remplacés par NULL, colonnes converties en nombre | Valeur inconnue : en inventer une fausserait les moyennes |
| loan | Date stockée en nombre AAMMJJ | Convertie avec '19' puis %Y | Évite l'ambiguïté du siècle |
| loan | Pas d'indicateur de défaut | Colonne is_default (1 pour B et D) | Variable à expliquer |
| client | birth_number encode date de naissance et sexe | Décodé en sexe et date_naissance | Âge et sexe utilisables pour la segmentation |
| card | issued en texte avec une heure | 6 premiers caractères convertis en date | Format cohérent avec les autres dates |
| trans | k_symbol : NULL et espace | Fusionnés en NULL avec NULLIF(TRIM()) | Même sens, évite des GROUP BY faussés |
| trans | bank manquante à 74,1 % | Laissée à NULL | Absence normale : seuls les virements externes ont une banque |
| trans | Colonne account ambiguë | Renommée account_partner | Éviter la confusion avec account_id |

## Contrôles effectués

- Lignes : district 77, loan 682, client 5 369, card 892, trans 1 056 320
- 76 défauts dans loan_clean (11,1 %)
- Dates comprises entre 1993 et 1998
- k_symbol à NULL : 535 314
- Plus petit birth_number : 110820 (6 chiffres, pas de zéro initial perdu)