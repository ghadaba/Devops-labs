# Lab 7 — ELK Stack dans Minikube

Ce TP reprend l'analyse des logs Apache de l'énoncé et déploie Elasticsearch,
Kibana, Logstash, Filebeat et Apache dans le namespace dédié `lab-7-elk`.

## Architecture

- Elasticsearch, Kibana, Logstash et Filebeat sont tous en version **9.5.7**.
- Apache écrit ses journaux dans un PVC partagé en lecture seule par Logstash
  et Filebeat. Le cluster Minikube étant mono-nœud, le volume `ReadWriteOnce`
  peut être monté par les Pods du laboratoire sur ce nœud.
- Logstash parse le format `common` d'Apache avec Grok et indexe les accès
  dans `apache-logstash-YYYY.MM.dd`.
- Filebeat utilise son module Apache; l'index `filebeat-*` et ses tableaux de
  bord sont initialisés par un Job ponctuel.
- Kibana et Apache sont exposés localement avec `kubectl port-forward`.
- La mémoire des conteneurs est limitée par un quota de namespace à 2,5 GiB.

> **Ressources requises :** libérer au moins 4 Go de mémoire Windows avant le
> démarrage. La vérification la plus récente indiquait seulement 1,5 Go libres;
> ne pas lancer le déploiement tant que la mémoire disponible est insuffisante.
>
> **Sécurité :** Elasticsearch n'utilise pas d'authentification dans ce
> laboratoire isolé. Ne pas exposer les Services à un réseau ou utiliser
> cette configuration en production.

## Prérequis et vérification

Depuis PowerShell :

```powershell
kubectl config use-context minikube
minikube status
Get-CimInstance Win32_OperatingSystem |
  Select-Object @{Name='Mémoire libre (Go)';Expression={[math]::Round($_.FreePhysicalMemory/1MB,1)}}
kubectl get nodes
```

Le cluster doit être actif et `minikube` doit être le contexte sélectionné.
Poursuivre seulement avec au moins 4 Go de mémoire disponible dans Windows.

## Déployer

Depuis ce dossier, créer le namespace et les ConfigMaps depuis les fichiers
de configuration fournis :

```powershell
kubectl apply -f .\k8s\00-namespace.yaml
kubectl apply -f .\k8s\01-storage.yaml
kubectl create configmap logstash-pipeline --from-file=apache.conf=.\logstash\pipeline\apache.conf -n lab-7-elk --dry-run=client -o yaml | kubectl apply -f -
kubectl create configmap filebeat-config --from-file=filebeat.yml=.\filebeat\filebeat.yml -n lab-7-elk --dry-run=client -o yaml | kubectl apply -f -
```

Démarrer les composants par étapes :

```powershell
kubectl apply -f .\k8s\02-elasticsearch.yaml
kubectl rollout status statefulset/elasticsearch -n lab-7-elk --timeout=5m
kubectl apply -f .\k8s\03-kibana.yaml
kubectl rollout status deployment/kibana -n lab-7-elk --timeout=5m
kubectl apply -f .\k8s\04-apache.yaml
kubectl rollout status deployment/apache -n lab-7-elk --timeout=3m
kubectl apply -f .\k8s\05-logstash.yaml
kubectl rollout status deployment/logstash -n lab-7-elk --timeout=5m
kubectl apply -f .\k8s\06-filebeat-setup.yaml
kubectl wait --for=condition=complete job/filebeat-setup -n lab-7-elk --timeout=5m
kubectl apply -f .\k8s\07-filebeat.yaml
kubectl rollout status deployment/filebeat -n lab-7-elk --timeout=3m
kubectl get pods,services,pvc -n lab-7-elk -o wide
```

Le Job `filebeat-setup` charge le modèle Elasticsearch et les tableaux de bord
Apache; son état `Complete` est attendu.

## Tester les composants et les logs

Pour ouvrir Kibana, laisser cette commande active dans un terminal :

```powershell
kubectl port-forward service/kibana 5601:5601 -n lab-7-elk
```

Ouvrir `http://localhost:5601` dans le navigateur. Dans un autre terminal,
tester Elasticsearch et Apache :

```powershell
kubectl port-forward service/elasticsearch 9200:9200 -n lab-7-elk
```

Dans une troisième fenêtre :

```powershell
Invoke-RestMethod http://localhost:9200/
Invoke-RestMethod http://localhost:9200/_cluster/health
```

Générer des accès Apache depuis un terminal :

```powershell
kubectl port-forward service/apache 8082:80 -n lab-7-elk
```

Puis, dans une autre fenêtre PowerShell :

```powershell
Invoke-WebRequest http://localhost:8082/ -UseBasicParsing
try {
    Invoke-WebRequest http://localhost:8082/page-inexistante -UseBasicParsing
} catch {
    Write-Output ("Réponse attendue pour la page inexistante : HTTP " + [int]$_.Exception.Response.StatusCode)
}
Start-Sleep -Seconds 20
kubectl logs deployment/logstash -n lab-7-elk --tail=50
kubectl logs deployment/filebeat -n lab-7-elk --tail=50
Invoke-RestMethod 'http://localhost:9200/_cat/indices/apache-logstash-*,filebeat-*?v'
```

La page d'accueil répond en HTTP 200 et l'URL inexistante en HTTP 404. Dans
Kibana, ouvrir **Discover** et choisir `filebeat-*` ou créer le data view
`apache-logstash-*` avec `@timestamp`. Le filtre `response: 404` met en
évidence la requête inexistante. Sous **Dashboard**, rechercher les tableaux
de bord Apache Filebeat.

## Captures

Enregistrer les images dans `captures` :

1. `01-stack-running.png` — Pods, Services et PVC `1/1` ou `Bound`.
2. `02-kibana.png` — page d'accueil Kibana et statut Elasticsearch.
3. `03-apache-logs.png` — requêtes HTTP 200/404 et index créé.
4. `04-discover.png` — événements `filebeat-*` ou `apache-logstash-*`.
5. `05-dashboard.png` — tableau de bord Apache Filebeat.

## Arrêter et nettoyer

Pour arrêter ELK sans supprimer le namespace ni les index :

```powershell
kubectl scale deployment kibana apache logstash filebeat --replicas=0 -n lab-7-elk
kubectl scale statefulset elasticsearch --replicas=0 -n lab-7-elk
```

Pour supprimer toutes les ressources et les deux PVC du TP :

```powershell
kubectl delete namespace lab-7-elk
```

Cette suppression efface définitivement les index Elasticsearch et les logs
Apache de ce laboratoire. Elle ne modifie pas le namespace Savebite ni son
PVC PostgreSQL.

## Reprendre les anciens labs

Les workloads des Labs 1–5 et l'add-on Ingress ont été retirés du cluster pour
faire de la place à ELK; leurs fichiers et rapports locaux sont conservés.
Savebite est suspendu, mais ses données PostgreSQL restent sur son PVC
`data-postgres-0`. Pour redémarrer Savebite :

```powershell
kubectl scale deployment grafana postgres-exporter prometheus savebite-api savebite-frontend --replicas=1 -n savebite
kubectl scale statefulset postgres --replicas=1 -n savebite
```

Pour relancer un TP précédent, réappliquer ses manifests ou réinstaller sa
release Helm depuis le dossier local du TP. Pour le Lab 2, réactiver d'abord
l'add-on `minikube addons enable ingress`.
