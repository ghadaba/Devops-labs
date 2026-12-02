# Rapport — Lab 3 : Manipulation avec Helm



## Objectifs

- Comprendre Chart, Release, Values et repository.
- Utiliser Helm pour installer, lister, mettre à jour, rollback et désinstaller.
- Créer et valider un chart avec Deployment, Service et ConfigMap.

## 1. Concepts et repository

Versions :

```text
helm version : À compléter
Kubernetes : À compléter
```

Commandes du dépôt :

```text
helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo update
helm search repo bitnami/nginx
helm show values bitnami/nginx
```

Disponibilité actuelle du chart Bitnami et observations :

```text
À compléter — le dépôt public peut faire évoluer ou retirer des charts.
```

**Capture 1 — Version Helm et recherche du chart :**  
Enregistrer sous `captures/01-helm-repository.png`.

![Version et dépôt Helm](captures/01-helm-repository.png)

## 2. Opérations sur une release

À compléter si `bitnami/nginx` est disponible. Les commandes et le namespace
dédié sont documentés dans `README.md`.

| Opération | Révision / résultat |
|---|---|
| Install `my-nginx` | À compléter |
| Upgrade | À compléter |
| Rollback vers la révision 1 | À compléter |
| Uninstall | À compléter |

**Capture 2 — Release et historique :**  
Enregistrer sous `captures/02-release-history.png`.

![Historique de release](captures/02-release-history.png)

## 3. Chart personnalisé

Chart : `mychart/`  
Templates : Deployment, Service ClusterIP, ConfigMap monté comme page HTML.

Validation :

```text
helm lint .\mychart : À compléter
helm install --dry-run --debug my-app .\mychart -n lab-3-helm : À compléter
```

**Capture 3 — Lint et rendu du chart :**  
Enregistrer sous `captures/03-chart-validation.png`.

![Validation du chart](captures/03-chart-validation.png)

## 4. Installation, upgrade et rollback du chart

Résultats :

```text
Installation : À compléter — vérifier 2/2 Pods Ready.
Upgrade avec prod-values.yaml : À compléter — vérifier 5 réplicas.
Rollback vers révision 1 : À compléter — vérifier le retour à 2 réplicas.
```

**Capture 4 — Pods, Service et ConfigMap :**  
Enregistrer sous `captures/04-custom-release.png`.

![Ressources du chart personnalisé](captures/04-custom-release.png)

