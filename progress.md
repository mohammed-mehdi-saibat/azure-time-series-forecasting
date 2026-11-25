# Suivi du projet — Azure Time Series Forecasting

## Informations générales

- Date de début : 23/11/2026
- Date de livraison : 27/11/2026 à 17h30
- Type de projet : Individuel
- Objectif : Prévision de la consommation électrique sur Microsoft Azure
- Contrainte : Réinitialisation quotidienne de l'environnement Azure à 17h30
- Région de déploiement : North Europe

---

## Phase 1 — Infrastructure Azure

- [x] Analyse du cahier des charges
- [x] Inspection initiale du jeu de données
- [x] Création de la structure du projet
- [x] Initialisation du dépôt Git
- [x] Création du dépôt GitHub
- [x] Création du groupe de ressources
- [x] Déploiement initial du compte de stockage
- [x] Téléchargement des informations de déploiement
- [x] Export du template ARM réutilisable
- [x] Identification de l'anomalie liée à l'espace de noms hiérarchique
- [x] Correction du template ARM
- [x] Installation et configuration d'Azure CLI
- [x] Authentification auprès d'Azure
- [x] Vérification de la souscription et du groupe de ressources
- [x] Validation du template ARM avec Azure CLI
- [x] Vérification de l'absence de conteneurs
- [x] Suppression du compte de stockage initial
- [x] Redéploiement du compte de stockage avec ARM
- [x] Vérification de la configuration ADLS Gen2
- [x] Développement du script PowerShell de restauration
- [x] Test du script sur l'infrastructure existante
- [x] Documentation de la procédure de restauration
- [x] Documentation des commandes Azure CLI
- [x] Documentation de la configuration du compte de stockage
- [x] Sauvegarde des preuves de réalisation
- [ ] Test de restauration après réinitialisation quotidienne
- [ ] Création du conteneur source
- [ ] Création du conteneur datalake
- [ ] Chargement du fichier CSV original
- [ ] Automatisation de la création des conteneurs
- [ ] Automatisation du chargement des données
- [ ] Création d'Azure Data Factory
- [ ] Sauvegarde de la configuration Azure Data Factory

## Phase 2 — Ingestion des données

- [ ] Configuration des Linked Services
- [ ] Configuration des datasets ADF
- [ ] Validation de la structure du fichier CSV
- [ ] Création du pipeline Copy Data
- [ ] Configuration dynamique du chemin /raw/YYYY/MM/DD/
- [ ] Exécution du pipeline d'ingestion
- [ ] Vérification de l'intégrité des données ingérées
- [ ] Supervision de l'exécution du pipeline
- [ ] Sauvegarde du pipeline
- [ ] Automatisation de la restauration du pipeline
- [ ] Documentation du processus d'ingestion

## Phase 3 — Azure Machine Learning

- [ ] Création du workspace Azure ML
- [ ] Configuration du Datastore
- [ ] Création du Compute Cluster
- [ ] Vérification du type de compute CPU
- [ ] Vérification de la machine Standard_DS11_v2
- [ ] Configuration du nombre minimum de nœuds à 0
- [ ] Configuration du nombre maximum de nœuds à 1
- [ ] Vérification de l'autoscaling
- [ ] Enregistrement du Dataset
- [ ] Sauvegarde des configurations Azure ML
- [ ] Documentation de l'environnement Azure ML

## Phase 4 — Pipeline Machine Learning

- [ ] Création du pipeline dans Azure ML Designer
- [ ] Analyse descriptive — Summarize Data
- [ ] Traitement des valeurs manquantes — Clean Missing Data
- [ ] Traitement des doublons — Remove Duplicate Rows
- [ ] Correction des types de données — Edit Metadata
- [ ] Feature engineering — Execute Python Script
- [ ] Extraction de la variable Hour
- [ ] Extraction de la variable Dayofweek
- [ ] Extraction de la variable Month
- [ ] Extraction de la variable Quarter
- [ ] Extraction de la variable Year
- [ ] Extraction de la variable Dayofyear
- [ ] Sélection des variables — Select Columns in Dataset
- [ ] Tri chronologique des observations
- [ ] Split temporel 80/20 — Split Data
- [ ] Sélection de l'algorithme de régression
- [ ] Entraînement du modèle — Train Model
- [ ] Prédiction sur les données de test — Score Model
- [ ] Évaluation du modèle — Evaluate Model
- [ ] Analyse et interprétation des métriques
- [ ] Sauvegarde des configurations et des résultats
- [ ] Documentation du pipeline Machine Learning

## Phase 5 — Modèle et inférence

- [ ] Enregistrement du modèle forecastingmodelv1
- [ ] Sauvegarde locale du modèle entraîné
- [ ] Création du pipeline d'inférence en temps réel
- [ ] Vérification du feature engineering lors de l'inférence
- [ ] Test du pipeline d'inférence
- [ ] Sauvegarde des configurations d'inférence
- [ ] Documentation du processus d'inférence

## Phase 6 — Gouvernance et documentation

- [ ] Création du catalogue de données
- [ ] Documentation de la qualité des données
- [ ] Documentation de la sécurité
- [ ] Documentation de la traçabilité
- [ ] Analyse de la conformité RGPD
- [ ] Documentation de l'architecture complète
- [ ] Documentation des résultats du modèle
- [ ] Documentation de la gestion des coûts
- [ ] Développement du script de sauvegarde
- [ ] Validation de la reproductibilité complète
- [ ] Finalisation du README.md
- [ ] Finalisation du rapport de projet
- [ ] Livraison du projet

---

## Configuration technique de référence

| Ressource / Paramètre | Configuration |
|---|---|
| Souscription | formation-devops-simplon |
| Groupe de ressources | saibat-mohammed-mehdi |
| Région des ressources du projet | North Europe |
| Compte de stockage | stconsumptionforecast |
| Type de stockage | StorageV2 |
| Performance | Standard |
| Redondance | LRS |
| Espace de noms hiérarchique | Activé |
| Niveau d'accès | Hot |
| Transfert sécurisé | HTTPS |
| Version TLS minimale | 1.2 |
| Accès anonyme aux blobs | Désactivé |
| Compute Cluster prévu | Standard_DS11_v2 |
| Type de compute | CPU |
| Nombre de vCPU | 2 |
| Mémoire RAM | 14 Go |
| Nombre minimum de nœuds | 0 |
| Nombre maximum de nœuds | 1 |
| Autoscaling | Activé |
| Stratégie de séparation des données | Temporelle |
| Données d'entraînement | 80 % |
| Données de test | 20 % |

Le compte de stockage a été déployé et vérifié. Les configurations relatives à Azure Machine Learning correspondent aux exigences du cahier des charges et restent à mettre en œuvre.

---

## Journal de bord

### 25/11/2026 — Infrastructure Azure, automatisation et reproductibilité

#### Travail réalisé

- Analyse des exigences fonctionnelles et techniques du cahier des charges.
- Inspection initiale du dataset PJME.
- Création de la structure locale du projet.
- Initialisation du dépôt Git et publication sur GitHub.
- Création du groupe de ressources Azure.
- Déploiement initial du compte de stockage Azure.
- Téléchargement des informations de déploiement.
- Export du template ARM et du fichier de paramètres.
- Identification de l'absence de la propriété isHnsEnabled dans le template ARM.
- Confirmation de la désactivation de l'espace de noms hiérarchique dans Azure Portal.
- Correction du template ARM.
- Installation et configuration d'Azure CLI.
- Authentification auprès de la souscription Azure.
- Vérification du groupe de ressources et des ressources existantes.
- Validation du template ARM corrigé.
- Vérification de l'absence de conteneurs dans le compte de stockage initial.
- Suppression du compte de stockage initial.
- Redéploiement du compte de stockage à partir du template ARM corrigé.
- Vérification de l'activation des fonctionnalités ADLS Gen2.
- Développement du script PowerShell de restauration.
- Test du script sur l'infrastructure existante.
- Rédaction de la procédure de restauration.
- Rédaction de la référence des commandes Azure CLI.
- Documentation de la configuration technique dans le rapport de projet.
- Conservation des captures d'écran comme preuves de réalisation.

#### Décisions techniques

- Utilisation de la région North Europe conformément au cahier des charges.
- Utilisation du niveau de performance Standard.
- Utilisation de la redondance locale LRS pour limiter les coûts.
- Activation de l'espace de noms hiérarchique pour bénéficier des fonctionnalités ADLS Gen2.
- Utilisation du niveau d'accès Hot pour les consultations fréquentes des données.
- Désactivation de l'accès anonyme aux blobs.
- Utilisation de Git et GitHub pour le versionnement et la traçabilité.
- Utilisation des templates ARM pour la reproductibilité de l'infrastructure.
- Utilisation d'Azure CLI et de PowerShell pour automatiser les déploiements.
- Déploiement des ressources uniquement lorsqu'elles sont nécessaires.
- Vérification des ressources existantes avant toute nouvelle création.

#### Difficultés rencontrées et solutions

| Difficulté | Solution apportée |
|---|---|
| Accès refusé à Azure Cost Management | Limitation de la consommation et documentation de la restriction |
| Réinitialisation quotidienne de l'environnement Azure | Conservation des configurations et développement d'une procédure de restauration |
| Espace de noms hiérarchique désactivé | Correction du template ARM et redéploiement du compte de stockage |
| Azure CLI non reconnu dans PowerShell | Actualisation de la variable d'environnement PATH |
| Erreur de lecture du template ARM | Vérification du JSON, de l'encodage et utilisation des chemins absolus |
| Erreur d'interprétation de la requête JMESPath sous Windows | Utilisation de PowerShell pour compter les conteneurs |

#### Preuves de réalisation

- `docs/screenshots/01-storage-account-deployment.png`
- `docs/screenshots/02-storage-account-hns-disabled.png`
- `docs/screenshots/03-arm-template-validation-success.png`
- `docs/screenshots/04-storage-account-arm-redeployment.png`
- `docs/screenshots/05-storage-account-hns-enabled.png`
- `docs/screenshots/06-deployment-script-test.png`

#### Fichiers de configuration et d'automatisation

- `infrastructure/storage-account/template.json`
- `infrastructure/storage-account/parameters.json`
- `scripts/deploy.ps1`
- `docs/restore.md`
- `docs/azure-cli.md`
- `docs/report.md`
- `progress.md`

#### État de la reproductibilité

Le redéploiement du compte de stockage à partir du template ARM a été réalisé avec succès.

Le script PowerShell permet de vérifier l'existence du compte de stockage, de le déployer s'il est absent et de contrôler la conformité de ses principales configurations.

Le fonctionnement du script a été testé sur une infrastructure existante.

La restauration automatique après une réinitialisation complète de l'environnement Azure reste à valider.

#### Prochaines étapes

1. Effectuer un commit des nouvelles configurations et de la documentation.
2. Publier les modifications sur GitHub.
3. Créer les conteneurs source et datalake.
4. Charger le fichier CSV original.
5. Automatiser la création des conteneurs et le chargement des données.
6. Déployer Azure Data Factory.
7. Développer le pipeline d'ingestion.

---

## Procédure de fin de journée

- [ ] Sauvegarder les nouvelles configurations Azure.
- [ ] Sauvegarder les scripts et les définitions des pipelines.
- [ ] Sauvegarder les données et les résultats disponibles.
- [ ] Conserver les captures d'écran importantes.
- [ ] Actualiser progress.md.
- [ ] Actualiser docs/report.md.
- [ ] Actualiser docs/restore.md.
- [ ] Actualiser docs/azure-cli.md.
- [ ] Vérifier l'absence d'informations sensibles dans les fichiers versionnés.
- [ ] Effectuer un commit Git.
- [ ] Publier les modifications sur GitHub.
- [ ] Vérifier la disponibilité des sauvegardes locales.

---

## Procédure de reprise quotidienne

1. Vérifier que la souscription Azure est active.
2. S'authentifier avec Azure CLI.
3. Récupérer la dernière version du projet depuis GitHub.
4. Vérifier les ressources Azure existantes.
5. Exécuter le script scripts/deploy.ps1.
6. Vérifier la conformité des ressources restaurées.
7. Effectuer les opérations de restauration manuelles encore nécessaires.
8. Reprendre le développement à partir de la dernière tâche validée.

La procédure détaillée est disponible dans docs/restore.md.