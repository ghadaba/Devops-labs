# Lab 2 — Application Ingress avancée

Ce TP déploie deux réplicas d'un serveur d'écho, les expose par un Service
`ClusterIP`, puis route `echo.lab.local` vers ce service avec un Ingress NGINX.
Toutes les ressources applicatives sont isolées dans le namespace `tp-ingress`.

## Prérequis

- `kubectl` configuré pour le profil Minikube.
- Minikube démarré.
- PowerShell (instructions Windows ci-dessous).

## Déployer

Depuis ce dossier :

```powershell
minikube addons enable ingress
kubectl rollout status deployment/ingress-nginx-controller -n ingress-nginx --timeout=240s
kubectl apply -f 01-namespace.yaml
kubectl apply -f 02-deployment.yaml -f 03-service.yaml -f 04-ingress.yaml
kubectl rollout status deployment/echo-server -n tp-ingress --timeout=180s
kubectl get pods,service,ingress -n tp-ingress
```

Le contrôleur Ingress est un add-on partagé du cluster Minikube. Il est activé
une seule fois et sert les Ingress de ce TP.

## Tester sans modifier le fichier hosts (recommandé sous Windows)

Dans un premier terminal, garder ce transfert de port actif :

```powershell
kubectl port-forward -n ingress-nginx service/ingress-nginx-controller 8080:80
```

Dans un deuxième terminal, tester la règle Ingress avec l'en-tête `Host` :

```powershell
curl.exe -i -H "Host: echo.lab.local" http://127.0.0.1:8080/
```

La réponse attendue est HTTP 200 et le corps doit contenir la méthode GET ainsi
que les en-têtes de la requête. Le port-forward reste actif tant que le premier
terminal n'est pas fermé.

Pour ouvrir le site dans un navigateur, ajoutez, dans le fichier Windows
`C:\Windows\System32\drivers\etc\hosts` lancé avec les droits administrateur,
la ligne suivante :

```text
127.0.0.1 echo.lab.local
```

Puis ouvrez `http://echo.lab.local:8080/` pendant que le port-forward tourne.
Supprimez cette ligne de `hosts` après le TP si elle ne vous est plus utile.

## Diagnostic

Avec le port-forward en cours dans un autre terminal :

```powershell
.\05-check.ps1
```

Le script `05-check.sh` fournit aussi les mêmes vérifications pour un
environnement Bash avec `kubectl` et `curl` installés.

## Nettoyer

La suppression du namespace retire les ressources du TP :

```powershell
kubectl delete namespace tp-ingress
```

L'add-on Ingress est partagé avec le cluster; ne le désactivez que si aucun
autre projet Minikube ne l'utilise.
