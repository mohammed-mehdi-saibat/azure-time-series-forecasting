# Inférence en temps réel — étape restante

Le job `pjme_training_v2` est terminé. `forecastingmodelv1:1` est enregistré et sauvegardé ; le pipeline d'inférence et son test ne sont pas encore réalisés.

## Procédure prévue

1. Dans Designer, ouvrir le job terminé et chercher l'option de création d'un pipeline d'inférence en temps réel, si disponible pour ce type de job.
2. Utiliser le modèle entraîné et reproduire les six variables calendaires (`Hour`, `Daysofweek`, `Month`, `Quarter`, `Year`, `Dayofyear`) à partir d'un horodatage fourni, sans utiliser la consommation réelle en entrée.
3. Vérifier le contrat d'entrée : le `_schema.json` exporté contient aussi `PJME_MW` (cible). Il faut confirmer que le scoring accepte une entrée sans cible ou adapter le pipeline / schéma conformément au modèle ; ne pas envoyer une consommation réelle comme feature de prédiction. Ne pas modifier les artefacts binaires du modèle.
4. Valider et tester avec un exemple. Si un service est demandé, vérifier les quotas et les autorisations de déploiement, puis tester une réponse réelle et sauvegarder les preuves.

Aucun endpoint, aucune réponse d'inférence et aucune restauration de l'inférence n'ont été validés.
