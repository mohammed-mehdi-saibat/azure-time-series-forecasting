# Procédure de restauration de l'environnement Azure

## Contexte

L'environnement Azure pédagogique est réinitialisé quotidiennement à 17h30. Les configurations et les scripts de déploiement sont donc conservés localement et versionnés sur GitHub.

## Prérequis

- Azure CLI installé et accessible.
- Accès à la souscription formation-devops-simplon.
- Groupe de ressources saibat-mohammed-mehdi accessible.
- Templates ARM disponibles dans le projet.
- Souscription Azure active.

## Restauration quotidienne

### 1. Authentification

```powershell
az login
```

### 2. Mise à jour du projet

```powershell
git pull origin main
```

### 3. Restauration de l'infrastructure

```powershell
.\scripts\deploy.ps1
```

### 4. Vérification

```powershell
az resource list --resource-group saibat-mohammed-mehdi --output table
```

## Ressources prises en charge

- Compte de stockage Azure ADLS Gen2.

## Ressources à intégrer progressivement

- Conteneurs et données.
- Azure Data Factory.
- Pipeline d'ingestion.
- Azure Machine Learning Workspace.
- Compute Cluster.
- Datastore et Dataset.
- Pipelines Machine Learning.

## Limitations actuelles

Le script nécessite un groupe de ressources existant et accessible. La restauration complète après réinitialisation quotidienne reste à tester.