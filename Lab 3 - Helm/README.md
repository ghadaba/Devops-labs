# Lab 3 — Manipulation avec Helm

Ce TP couvre les concepts Helm, les opérations sur une release publique, puis
la création d'un chart local avec Deployment, Service et ConfigMap.
Les ressources des exercices sont isolées dans le namespace `lab-3-helm`.

## Prérequis

- Helm 3 or later (`helm version`; this TP was validated with Helm v4.3.2).
- `kubectl` configuré sur Minikube.
- Minikube démarré.

## Partie 1 — Concepts

- **Chart** : paquet Helm contenant les métadonnées, valeurs et templates.
- **Release** : instance d'un chart installée dans un namespace.
- **Values** : paramètres fournis aux templates.
- **Repository** : index de charts téléchargeables.

## Partie 2 — Dépôt public et release Bitnami

Les charts Bitnami et les versions publiées évoluent. Vérifier la disponibilité
du chart avant de lancer les commandes d'installation.

```powershell
helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo update
helm search repo bitnami/nginx
helm show values bitnami/nginx
```

Si `bitnami/nginx` est toujours proposé par le dépôt :

```powershell
kubectl create namespace lab-3-helm --dry-run=client -o yaml | kubectl apply -f -
helm install my-nginx bitnami/nginx -n lab-3-helm --set service.type=ClusterIP --wait --timeout 300s
helm list -n lab-3-helm
helm history my-nginx -n lab-3-helm
helm upgrade my-nginx bitnami/nginx -n lab-3-helm --set replicaCount=2 --set service.type=ClusterIP
helm rollback my-nginx 1 -n lab-3-helm
helm uninstall my-nginx -n lab-3-helm
```

La source du TP propose `image.tag=1.25`, mais le chart Bitnami disponible au
moment de ce TP utilise une version plus récente (NGINX 1.31.10) et des images
qui peuvent évoluer. L'upgrade modifie donc `replicaCount` pour démontrer la
révision sans forcer une ancienne image.

Le fichier `custom-values.yaml` reprend l'exercice avec trois réplicas,
ClusterIP et l'Ingress `nginx.local` :

```powershell
helm install my-nginx bitnami/nginx -n lab-3-helm -f .\custom-values.yaml --wait --timeout 300s
helm get manifest my-nginx -n lab-3-helm
helm uninstall my-nginx -n lab-3-helm
```

Les valeurs d'un chart tiers peuvent changer : vérifier les clés supportées
avec `helm show values` avant de l'utiliser.

## Partie 3 — Chart personnalisé

Le chart prêt à tester est dans `mychart/`. Il contient un Deployment Nginx
configuré par `values.yaml`, un Service ClusterIP et un ConfigMap monté comme
page d'accueil HTML.

Valider le chart et afficher le rendu sans l'installer :

```powershell
helm lint .\mychart
helm template my-app .\mychart -n lab-3-helm
helm install --dry-run=client --debug my-app .\mychart -n lab-3-helm
```

Installer et vérifier :

```powershell
kubectl create namespace lab-3-helm --dry-run=client -o yaml | kubectl apply -f -
helm install my-app .\mychart -n lab-3-helm
kubectl rollout status deployment/my-app-mychart -n lab-3-helm --timeout=180s
kubectl get deployments,pods,services,configmaps -n lab-3-helm
helm get manifest my-app -n lab-3-helm
```

Pour afficher la page servie par le chart :

```powershell
kubectl port-forward -n lab-3-helm service/my-app-mychart-service 8081:80
```

Laisser le port-forward ouvert et visiter `http://127.0.0.1:8081/`.

Mettre à jour à cinq réplicas avec les valeurs de production, puis revenir à
la révision 1 :

```powershell
helm upgrade my-app .\mychart -n lab-3-helm -f .\prod-values.yaml
kubectl rollout status deployment/my-app-mychart -n lab-3-helm --timeout=180s
helm history my-app -n lab-3-helm
helm rollback my-app 1 -n lab-3-helm
kubectl rollout status deployment/my-app-mychart -n lab-3-helm --timeout=180s
```

Après le rollback, le chart revient à deux réplicas et au nom d'environnement
`dev`.

## Empaqueter et nettoyer

```powershell
helm package .\mychart
helm uninstall my-app -n lab-3-helm
helm uninstall my-nginx -n lab-3-helm
```

Pour supprimer aussi le namespace dédié :

```powershell
kubectl delete namespace lab-3-helm
```

L'ajout d'un dépôt HTTP local nécessite un serveur de charts avec un index
`index.yaml`; une simple URL `localhost:8080/charts` ne suffit pas à créer un
dépôt Helm valide.
