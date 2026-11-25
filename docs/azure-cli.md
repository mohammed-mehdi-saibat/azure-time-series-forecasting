# Référence des commandes Azure CLI

## Authentification et souscription

| Commande | Description |
|---|---|
| `az --version` | Vérifier l'installation d'Azure CLI |
| `az login` | S'authentifier auprès d'Azure |
| `az account show` | Consulter la souscription active |
| `az account set` | Sélectionner une souscription |

## Gestion des ressources

| Commande | Description |
|---|---|
| `az group show` | Consulter un groupe de ressources |
| `az resource list` | Lister les ressources Azure |
| `az storage account show` | Consulter un compte de stockage |
| `az storage account delete` | Supprimer un compte de stockage |
| `az storage container list` | Lister les conteneurs |

## Infrastructure as Code

| Commande | Description |
|---|---|
| `az deployment group validate` | Valider un template ARM sans déployer les ressources |
| `az deployment group create` | Déployer les ressources définies dans un template ARM |

## Paramètres importants

| Paramètre | Description |
|---|---|
| `--resource-group` | Groupe de ressources cible |
| `--template-file` | Chemin du template ARM |
| `--parameters` | Paramètres du déploiement |
| `--output table` | Affichage sous forme de tableau |
| `--output json` | Affichage au format JSON |
| `--output tsv` | Affichage sous forme de valeurs séparées par des tabulations |
| `--query` | Filtrage des résultats avec JMESPath |
| `--mode Incremental` | Déploiement incrémental |
| `--auth-mode login` | Authentification via Microsoft Entra ID |

## Problèmes rencontrés

- Variable PATH non actualisée dans PowerShell.
- Erreur de lecture du template résolue après vérification de l'encodage et utilisation des chemins absolus.
- Problème d'interprétation des parenthèses JMESPath sous Windows, contourné avec PowerShell.