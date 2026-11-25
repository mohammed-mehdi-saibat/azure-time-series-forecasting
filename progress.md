# Suivi du projet — Azure Time Series Forecasting

## Informations générales

- Date de début : 23/11/2026
- Date de livraison : 27/11/2026 à 17h30
- Type de projet : Individuel
- Objectif : Prévision de la consommation électrique sur Microsoft Azure

## Phase 1 — Infrastructure Azure

- [x] Analyse du cahier des charges
- [x] Inspection initiale du jeu de données
- [x] Création de la structure du projet
- [x] Création du groupe de ressources
- [x] Déploiement du compte de stockage
- [x] Téléchargement des informations de déploiement
- [ ] Export du template ARM réutilisable
- [ ] Vérification de la configuration ADLS Gen2
- [ ] Création des conteneurs
- [ ] Création d'Azure Data Factory

## Phase 2 — Ingestion des données

- [ ] Configuration des Linked Services
- [ ] Configuration des datasets ADF
- [ ] Validation de la structure du fichier CSV
- [ ] Création du pipeline Copy Data
- [ ] Organisation des données dans /raw/YYYY/MM/DD/
- [ ] Exécution et validation du pipeline
- [ ] Sauvegarde du pipeline

## Phase 3 — Azure Machine Learning

- [ ] Création du workspace
- [ ] Configuration du Datastore
- [ ] Création du Compute Cluster
- [ ] Enregistrement du Dataset

## Phase 4 — Pipeline Machine Learning

- [ ] Analyse descriptive
- [ ] Traitement des valeurs manquantes
- [ ] Traitement des doublons
- [ ] Correction des types de données
- [ ] Feature engineering
- [ ] Sélection des variables
- [ ] Split temporel 80/20
- [ ] Entraînement du modèle
- [ ] Prédiction sur les données de test
- [ ] Évaluation du modèle

## Phase 5 — Modèle et inférence

- [ ] Enregistrement du modèle
- [ ] Création du pipeline d'inférence
- [ ] Sauvegarde du modèle et des résultats

## Phase 6 — Gouvernance et documentation

- [ ] Catalogue de données
- [ ] Documentation de la sécurité
- [ ] Conformité RGPD
- [ ] Validation de la reproductibilité
- [ ] Finalisation du rapport

---

## Journal de bord

### 25/11/2026 — Infrastructure Azure

**Travail réalisé**

- Analyse des exigences fonctionnelles et techniques.
- Inspection initiale du dataset PJME.
- Création de la structure locale du projet.
- Création du groupe de ressources.
- Déploiement du compte de stockage Azure.
- Téléchargement des informations de déploiement.

**Décisions techniques**

- Région cible : North Europe.
- Performance cible : Standard.
- Redondance cible : LRS.
- Activation prévue de l'espace de noms hiérarchique.
- Utilisation de Git pour le versionnement.
- Utilisation des templates ARM pour la reproductibilité.

**Difficultés rencontrées**

- Accès refusé à Azure Cost Management.
- Réinitialisation quotidienne de l'environnement Azure.

**Solutions envisagées**

- Sauvegarde locale des configurations et des données.
- Export des templates ARM.
- Conservation des captures d'écran.
- Versionnement du code source.

**Prochaine étape**

Exporter le template ARM du compte de stockage et vérifier sa configuration.