# Lab 4 — ConfigMaps et Secrets avec Helm

Ce chart crée une ConfigMap, un Secret et trois Pods de démonstration qui
consomment ces données par variables d'environnement, volume monté et commande
avec arguments. Les ressources sont isolées dans le namespace `lab-4-config`.

> **Données d'exercice uniquement :** `admin` est un nom de démonstration et
> le mot de passe est vide. `b64enc` encode le Secret en Base64, mais ne le
> chiffre pas. Les valeurs Helm et l'historique de release peuvent exposer les
> données configurées.

## Prérequis

- Helm et `kubectl` disponibles.
- Minikube démarré.

## Vérifier et installer

Depuis ce dossier :

```powershell
helm lint .\tp-config
helm template tp-config .\tp-config -n lab-4-config
kubectl create namespace lab-4-config --dry-run=client -o yaml | kubectl apply -f -
helm install tp-config .\tp-config -n lab-4-config --wait --timeout 180s
kubectl get deployments,pods,configmaps,secrets -n lab-4-config
```

Le chart crée les ressources `tp-config-config` et `tp-config-secret`, ainsi
que les Deployments `tp-config-env`, `tp-config-volume` et `tp-config-args`.

## Voir les trois méthodes d'injection

```powershell
kubectl logs deployment/tp-config-env -n lab-4-config
kubectl logs deployment/tp-config-volume -n lab-4-config
kubectl logs deployment/tp-config-args -n lab-4-config
```

Résultats attendus :

- **Variables d'environnement** : `USER=admin, PASS=, COLOR=yellow`.
- **Volume ConfigMap** : les propriétés `app.name=myapp` et `app.env=dev`.
- **Commande avec volumes** : le nom d'utilisateur et la couleur lus depuis les fichiers montés.

## Inspecter les données

Afficher les métadonnées et les clés du Secret sans imprimer le mot de passe :

```powershell
kubectl describe secret tp-config-secret -n lab-4-config
```

Décoder le nom d'utilisateur (exercice uniquement) :

```powershell
$encoded = kubectl get secret tp-config-secret -n lab-4-config -o jsonpath='{.data.username}'
[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($encoded))
```

La sortie attendue est `admin`. Éviter d'afficher ou de copier le Secret complet
dans des journaux ou des captures destinées à être partagées.

## Nettoyer

```powershell
helm uninstall tp-config -n lab-4-config
kubectl delete namespace lab-4-config
```
