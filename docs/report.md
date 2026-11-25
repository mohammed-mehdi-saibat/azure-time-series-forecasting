# Conception d'un pipeline de prévision de la consommation électrique sur Microsoft Azure

## 1. Configuration de l'infrastructure Azure

### 1.1. Création du compte de stockage

Un compte de stockage Azure a été déployé afin de centraliser les données nécessaires au pipeline de prévision de la consommation électrique.

Ce compte de stockage constitue le point central de stockage des données utilisées par Azure Data Factory et Azure Machine Learning.

![Déploiement initial du compte de stockage](screenshots/01-storage-account-deployment.png)

*Figure 1 — Déploiement initial du compte de stockage Azure.*

### 1.2. Configuration technique

| Paramètre | Valeur |
|---|---|
| Nom du compte | stconsumptionforecast |
| Région | North Europe |
| Type de compte | StorageV2 |
| Performance | Standard |
| Redondance | LRS |
| Espace de noms hiérarchique | Activé |
| Niveau d'accès | Hot |
| Transfert sécurisé | HTTPS |
| Version TLS minimale | 1.2 |
| Accès anonyme aux blobs | Désactivé |
| Chiffrement | Clés gérées par Microsoft |
| Suppression réversible | 7 jours |

### 1.3. Justification des choix techniques

- **North Europe :** respect des exigences géographiques du cahier des charges.
- **StorageV2 :** compatibilité avec les fonctionnalités nécessaires au stockage et au traitement des données.
- **Standard :** niveau de performance suffisant pour le volume de données du projet.
- **LRS :** optimisation des coûts grâce à une réplication locale des données.
- **Hierarchical Namespace :** activation des fonctionnalités Azure Data Lake Storage Gen2, permettant notamment l'organisation hiérarchique des données et la gestion fine des droits d'accès.
- **Hot :** niveau d'accès adapté aux consultations fréquentes des données.
- **HTTPS et TLS 1.2 :** sécurisation des échanges entre les services.
- **Désactivation de l'accès anonyme :** prévention des accès non authentifiés aux données.
- **Suppression réversible :** protection contre la suppression accidentelle des blobs et des conteneurs.

### 1.4. Identification d'une anomalie de configuration

Lors de l'audit du template ARM, l'absence de la propriété `isHnsEnabled` a été identifiée.

Une vérification dans Azure Portal a confirmé que l'espace de noms hiérarchique était désactivé.

Cette configuration ne répondait pas aux exigences du cahier des charges concernant Azure Data Lake Storage Gen2.

![Espace de noms hiérarchique désactivé](screenshots/02-storage-account-hns-disabled.png)

*Figure 2 — Identification de l'anomalie de configuration.*

### 1.5. Correction et validation du template ARM

La propriété suivante a été ajoutée au template ARM du compte de stockage :

`"isHnsEnabled": true`

Le template corrigé a été versionné sur GitHub, puis validé à l'aide de la commande `az deployment group validate`.

Cette validation permet de détecter certaines erreurs de configuration avant le déploiement effectif des ressources.

![Validation du template ARM](screenshots/03-arm-template-validation-success.png)

*Figure 3 — Validation du template ARM avec Azure CLI.*

### 1.6. Redéploiement de l'infrastructure

Après avoir vérifié l'absence de conteneurs dans le compte de stockage initial, celui-ci a été supprimé puis recréé à partir du template ARM corrigé.

Le redéploiement a été effectué avec Azure CLI en utilisant la commande `az deployment group create` en mode incrémental.

Cette opération constitue une première validation de la reproductibilité du déploiement de l'infrastructure.

![Redéploiement du compte de stockage](screenshots/04-storage-account-arm-redeployment.png)

*Figure 4 — Redéploiement du compte de stockage à partir du template ARM.*

### 1.7. Vérification de la configuration ADLS Gen2

Après le redéploiement, la configuration du compte de stockage a été vérifiée à l'aide d'Azure CLI.

La propriété `isHnsEnabled` retourne désormais la valeur `true`, confirmant l'activation de l'espace de noms hiérarchique.

![Activation de l'espace de noms hiérarchique](screenshots/05-storage-account-hns-enabled.png)

*Figure 5 — Vérification de l'activation des fonctionnalités ADLS Gen2.*

## 2. Automatisation et reproductibilité

### 2.1. Contrainte de l'environnement pédagogique

L'environnement Azure pédagogique est soumis à une réinitialisation quotidienne à 17h30.

Cette contrainte nécessite la mise en place d'une stratégie de sauvegarde et de restauration permettant de reprendre le développement sans reconfigurer manuellement l'ensemble des ressources.

### 2.2. Infrastructure as Code

Une approche Infrastructure as Code (IaC) a été adoptée afin de définir et de conserver les configurations de l'infrastructure Azure sous forme de fichiers versionnés.

Les configurations du compte de stockage sont conservées dans les fichiers suivants :

- `infrastructure/storage-account/template.json`
- `infrastructure/storage-account/parameters.json`

Cette approche facilite la reproductibilité, la traçabilité et la maintenance de l'infrastructure.

### 2.3. Automatisation avec Azure CLI et PowerShell

Azure CLI a été installé et configuré afin de permettre la gestion des ressources Azure depuis un terminal.

Un script PowerShell, disponible dans `scripts/deploy.ps1`, a été développé pour automatiser le déploiement du compte de stockage.

Le script assure les opérations suivantes :

- Sélection de la souscription Azure.
- Vérification de l'existence du groupe de ressources.
- Vérification de l'existence du compte de stockage.
- Validation du template ARM si nécessaire.
- Déploiement du compte de stockage s'il est absent.
- Vérification de la région, de la redondance et de l'espace de noms hiérarchique.
- Gestion des erreurs de déploiement.

Le script évite de recréer inutilement une ressource existante et interrompt son exécution lorsqu'une configuration non conforme est détectée.

### 2.4. Test du script de déploiement

Le script PowerShell a été exécuté sur l'environnement Azure existant afin de vérifier son fonctionnement.

Le test permet de vérifier la détection du compte de stockage existant ainsi que la conformité de sa configuration.

![Test du script de déploiement](screenshots/06-deployment-script-test.png)

*Figure 6 — Test du script PowerShell de déploiement et de vérification.*

La restauration automatique après une réinitialisation complète de l'environnement reste à valider.

### 2.5. Versionnement et traçabilité

Git et GitHub sont utilisés pour conserver l'historique des modifications apportées au projet.

Les templates ARM, les scripts d'automatisation, la documentation et les preuves de réalisation sont versionnés afin de faciliter les audits techniques et la reproduction du projet.

Les données et les informations sensibles sont conservées séparément des fichiers versionnés.

Les documents suivants assurent le suivi du projet :

| Document | Responsabilité |
|---|---|
| README.md | Présentation générale du projet |
| progress.md | Suivi des tâches et journal de bord |
| docs/report.md | Rapport technique du projet |
| docs/restore.md | Procédure de restauration |
| docs/azure-cli.md | Référence des commandes Azure CLI |
| docs/data_catalog.md | Catalogue et gouvernance des données |

## 3. Gestion des coûts

Dans le cadre de ce projet pédagogique, plusieurs décisions techniques ont été prises afin de limiter les coûts :

- Utilisation du niveau de performance Standard.
- Utilisation de la redondance LRS.
- Déploiement progressif des ressources nécessaires.
- Réutilisation des ressources existantes lorsqu'elles sont conformes.
- Évitement des services supplémentaires non nécessaires.

L'accès à Azure Cost Management étant restreint par les permissions de la souscription pédagogique, les coûts réels n'ont pas pu être consultés.

La stratégie repose donc sur la limitation de la consommation et l'optimisation de la configuration des ressources.