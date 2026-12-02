# Rapport — Lab 1 : Mini-déploiement Nginx

## Objectifs

- Déployer deux réplicas de Nginx.
- Exposer Nginx à l'intérieur du cluster avec un Service `ClusterIP`.
- Exposer Nginx sur un port du nœud avec un Service `NodePort` (`30080`).
- Vérifier le routage des deux Services.

## Réalisation

Les manifestes utilisés sont `namespace.yaml`, `deployment.yaml`,
`service-clusterip.yaml` et `service-nodeport.yaml`.

### 1. Déploiement et état des Pods

Commande(s) exécutée(s) :

```text
kubectl apply -f namespace.yaml
kubectl apply -f deployment.yaml -f service-clusterip.yaml -f service-nodeport.yaml
kubectl rollout status deployment/nginx-deployment -n lab-1-services --timeout=120s
kubectl get deployments,pods,services -n lab-1-services
```

Résultat observé :

```text
Deployment disponible : 2/2 réplicas.
Les deux Pods sont Running et Ready.
```

**Capture d'écran 1 — Pods et Deployment :**  
Exécuter la commande ci-dessus, puis enregistrer la capture sous
`captures/01-pods-deployment.png`.

![Pods et Deployment](captures/01-pods-deployment.png)

### 2. Service ClusterIP

Commande de test exécutée :

```text
kubectl run curl-test -n lab-1-services --image=curlimages/curl:8.12.1 --restart=Never --rm -i -- curl -sS -o /dev/null -w 'HTTP %{http_code}\n' http://nginx-clusterip
```
Résultat observé : `HTTP 200`.

**Capture d'écran 2 — Test du Service ClusterIP :**  
Enregistrer la capture du résultat sous `captures/02-clusterip.png`.

![Test ClusterIP](captures/02-clusterip.png)

### 3. Service NodePort

Commande à exécuter dans un terminal dédié :

```text
minikube service nginx-nodeport -n lab-1-services --url
```

URL temporaire affichée par Minikube :

```text
À recopier ici — cette URL change à chaque lancement.
```

Résultat du test effectué : HTTP 200, page d'accueil Nginx détectée.

Prendre la capture dans le navigateur pendant que le terminal Minikube reste
ouvert.

**Capture d'écran 3 — Page Nginx via NodePort :**  
Relancer la commande NodePort dans un terminal et le laisser ouvert. Ouvrir
l'URL qu'il affiche dans le navigateur, puis enregistrer la capture sous
`captures/03-nodeport-nginx.png`.

![Page Nginx via NodePort](captures/03-nodeport-nginx.png)

## Bilan

**Différence observée entre ClusterIP et NodePort :**  
`ClusterIP` fournit une adresse interne au cluster et permet aux Pods de joindre
Nginx sur le port 80; il n'expose pas directement le service à l'hôte.
`NodePort` publie également le service sur le port 30080 du nœud. Avec Minikube
et le pilote Docker sous Windows, `minikube service ... --url` ouvre un tunnel
local temporaire pour accéder à ce service.

**Difficultés rencontrées et solution :**  
Une première URL Minikube a renvoyé `ERR_CONNECTION_REFUSED` parce que le
tunnel associé à cette URL n'était plus actif. J'ai relancé
`minikube service nginx-nodeport -n lab-1-services --url`, gardé le terminal
ouvert, puis utilisé l'URL courante (`http://127.0.0.1:51531/`). La page
« Welcome to nginx! » s'est alors affichée. L'URL locale est temporaire et
change à chaque lancement.

**Conclusion :**  
Le Deployment maintient deux Pods Nginx prêts et les deux Services les
atteignent correctement : le test interne ClusterIP a renvoyé HTTP 200, et la
page Nginx a été servie par le NodePort. Les ressources du TP restent isolées
dans le namespace `lab-1-services`.
