# Lab 1 — Mini-déploiement Nginx et Services Kubernetes

Ce dossier contient un Deployment Nginx de deux réplicas et deux Services :
`ClusterIP` pour l'accès interne au cluster et `NodePort` pour l'accès externe.
Les ressources sont isolées dans le namespace `lab-1-services`.

## Prérequis

- `kubectl` configuré pour le cluster Minikube.
- Minikube démarré (`minikube status`).

## Déployer

Depuis ce dossier, exécuter :

```powershell
kubectl apply -f namespace.yaml
kubectl apply -f deployment.yaml -f service-clusterip.yaml -f service-nodeport.yaml
kubectl rollout status deployment/nginx-deployment -n lab-1-services --timeout=120s
```

## Vérifier

```powershell
kubectl get deployments,pods,services -n lab-1-services
kubectl describe service nginx-clusterip -n lab-1-services
kubectl describe service nginx-nodeport -n lab-1-services
```

Tester le Service `ClusterIP` depuis un Pod temporaire :

```powershell
kubectl run curl-test -n lab-1-services --image=curlimages/curl:8.12.1 --restart=Never --rm -i -- curl -sS http://nginx-clusterip
```

La réponse attendue est la page d'accueil HTML de Nginx.

Tester le Service `NodePort` dans Minikube :

```powershell
minikube service nginx-nodeport -n lab-1-services --url
```

Ouvrir l'URL retournée dans un navigateur. Le port du service sur les nœuds est
`30080`. La méthode Minikube `--url` est utilisée ici pour afficher l'adresse à
visiter sans ouvrir automatiquement un navigateur.

## Nettoyer

La suppression du namespace retire toutes les ressources de ce TP :

```powershell
kubectl delete namespace lab-1-services
```
