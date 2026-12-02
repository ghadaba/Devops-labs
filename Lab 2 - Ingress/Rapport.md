# Rapport — Lab 2 : Application Ingress avancée

## Objectifs

- Déployer deux réplicas de `echo-server` avec une `readinessProbe`.
- Exposer les Pods par le Service interne `echo-svc` (ClusterIP).
- Router l'hôte `echo.lab.local` vers ce Service avec Ingress NGINX.
- Vérifier la réponse HTTP en passant par le contrôleur Ingress.

## Réalisation

Manifestes : `01-namespace.yaml`, `02-deployment.yaml`, `03-service.yaml` et
`04-ingress.yaml`.

### 1. Contrôleur Ingress et déploiement

Commandes exécutées :

```text
minikube addons enable ingress
kubectl rollout status deployment/ingress-nginx-controller -n ingress-nginx --timeout=240s
kubectl apply -f 01-namespace.yaml
kubectl apply -f 02-deployment.yaml -f 03-service.yaml
kubectl apply -f 04-ingress.yaml
kubectl rollout status deployment/echo-server -n tp-ingress --timeout=240s
```

État obtenu :

```text
Deployment echo-server : 2/2 réplicas disponibles.
Les deux Pods sont Running et Ready.
IngressClass : nginx (contrôleur k8s.io/ingress-nginx).
Hôte déclaré : echo.lab.local.
```

**Capture 1 — Pods Ready et ressources :**  
Enregistrer sous `captures/01-deploiement.png`.

![Déploiement echo-server](captures/01-deploiement.png)

### 2. Service ClusterIP et endpoints

Commande exécutée :

```text
kubectl get service,endpoints -n tp-ingress
```

Observations :

```text
Service echo-svc : ClusterIP, port 80/TCP.
Endpoints prêts : 10.244.0.17:8080 et 10.244.0.18:8080.
```

**Capture 2 — Service et endpoints :**  
Enregistrer sous `captures/02-service-endpoints.png`.

![Service et endpoints](captures/02-service-endpoints.png)

### 3. Test de la règle Ingress

Dans un premier terminal, le port-forward reste actif :

```text
kubectl port-forward -n ingress-nginx service/ingress-nginx-controller 8080:80
```

Dans un second terminal :

```text
curl.exe -i -H "Host: echo.lab.local" http://127.0.0.1:8080/
```

Résultat HTTP / extrait de la réponse :

```text
HTTP 200.
Le corps echo-server indique method=GET, real path=/ et host=echo.lab.local.
```

**Capture 3 — Réponse via Ingress :**  
Enregistrer sous `captures/03-test-ingress.png`.

![Test de l'Ingress](captures/03-test-ingress.png)

## Bilan

**Rôle de l'Ingress par rapport au Service ClusterIP :**  
Le Service ClusterIP fournit le point d'accès interne stable vers les Pods.
L'Ingress ajoute le routage HTTP par nom d'hôte et transmet les requêtes à ce
Service; il ne remplace pas le Service.

**Rôle de la readinessProbe observé pendant le déploiement :**  
La sonde HTTP `/healthz` a permis au Deployment de déclarer les deux Pods Ready.
Ils ont ensuite été ajoutés aux endpoints du Service.

**Difficultés rencontrées et solution :**  
La première création de la ressource Ingress a échoué car le contrôleur et son
webhook de validation n'avaient pas encore fini de démarrer. Après vérification
du contrôleur `Running` et de son rollout, l'application du manifeste a réussi.
Pour tester sous Windows sans modifier le fichier `hosts`, un port-forward a
été utilisé et la requête a fourni l'en-tête `Host: echo.lab.local`.

**Conclusion :**  
Le contrôleur NGINX a routé avec succès l'hôte `echo.lab.local` vers le Service
ClusterIP `echo-svc`. Le test a renvoyé HTTP 200 avec les détails de la requête
dans la réponse echo-server.
