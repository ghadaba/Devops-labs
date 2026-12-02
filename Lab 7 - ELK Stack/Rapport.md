# Rapport — Lab 7 : ELK Stack dans Minikube

## Objectifs

- Déployer Elasticsearch, Kibana, Logstash, Filebeat et Apache dans Minikube.
- Parser les logs d'accès Apache avec Grok et les indexer dans Elasticsearch.
- Utiliser le module Apache Filebeat et consulter ses tableaux de bord.

## 1. Préparation et ressources

Le namespace dédié est `lab-7-elk`. Les composants Elastic sont configurés
en version `9.5.7`; le quota limite les ressources à 2,5 GiB de mémoire et
les index sont persistés sur un PVC.

Les workloads des Labs 1–5 et l'add-on Ingress ont été retirés du cluster pour
libérer de la mémoire. Les fichiers locaux des labs sont conservés. Les
ressources Savebite ont été mises à zéro réplique; son PVC PostgreSQL de 2 Go
est conservé et toujours lié.

**État du cluster avant le déploiement ELK :**  
Après le nettoyage, le conteneur Minikube utilisait environ 1,3 GiB; Windows
affichait environ 1,4 GiB de mémoire libre à la dernière vérification. Le
namespace, le quota, les deux PVC et les ConfigMaps ELK sont créés; les PVC
sont liés. Les Pods ELK n'ont pas encore été lancés. L'accès à l'API Minikube
a été rétabli en sélectionnant le contexte `minikube`.

**Résultat d'exécution ELK :** à compléter après le déploiement. Ne pas
démarrer tant que la mémoire disponible n'atteint pas au moins 4 Go.

**Capture 1 — Pods, services et stockage ELK :**  
Enregistrer sous `captures/01-stack-running.png`.

![État des services ELK](captures/01-stack-running.png)

## 2. Elasticsearch et Kibana

Elasticsearch est exposé dans le cluster sur le service `elasticsearch:9200`.
Kibana est accessible depuis le poste avec un port-forward vers le service
`kibana:5601`.

**Résultat d'exécution :** à compléter après vérification des endpoints.

**Capture 2 — Accueil Kibana et état Elasticsearch :**  
Enregistrer sous `captures/02-kibana.png`.

![Kibana et Elasticsearch](captures/02-kibana.png)

## 3. Logstash et logs Apache

Apache écrit ses journaux d'accès dans le PVC `apache-logs`, partagé sur le
nœud Minikube avec Logstash et Filebeat. Logstash utilise le filtre
`COMMONAPACHELOG`, convertit le code HTTP et le nombre d'octets en nombres,
puis envoie les événements vers `apache-logstash-YYYY.MM.dd`.

**Résultat d'exécution :** à compléter après génération de requêtes HTTP 200
et 404 et vérification de l'index.

**Capture 3 — Logs Apache et index Elasticsearch :**  
Enregistrer sous `captures/03-apache-logs.png`.

![Logs Apache](captures/03-apache-logs.png)

## 4. Filebeat et exploration Kibana

Le Job `filebeat-setup` charge le modèle d'index et les tableaux de bord.
Filebeat utilise le module Apache pour analyser les accès et erreurs sous
l'index `filebeat-*`.

**Résultat d'exécution :** à compléter après validation dans Discover et
Dashboard.

**Capture 4 — Événements Apache dans Discover :**  
Enregistrer sous `captures/04-discover.png`.

![Logs dans Discover](captures/04-discover.png)

**Capture 5 — Tableau de bord Apache Filebeat :**  
Enregistrer sous `captures/05-dashboard.png`.

![Dashboard Apache](captures/05-dashboard.png)

## Bilan

**Rôle des composants :**  
Elasticsearch indexe et recherche les événements. Logstash collecte et
transforme les logs avec ses plugins. Filebeat collecte les fichiers et son
module Apache fournit les règles d'analyse et les tableaux de bord. Kibana
permet d'explorer et de visualiser les données.

**Différence entre Logstash et Filebeat dans ce TP :**  
Logstash parse explicitement le format Apache `common` avec Grok et indexe
dans `apache-logstash-*`. Filebeat utilise le module Apache et produit les
événements `filebeat-*`.

**Sécurité et stockage :**  
La sécurité Elasticsearch est désactivée pour ce TP local uniquement. Les
services ne sont accessibles que par port-forward; ne pas les exposer à un
réseau ni réutiliser cette configuration en production. La suppression du
namespace `lab-7-elk` supprime aussi les données de ses PVC.

**Conclusion :**  
Les anciens workloads inutiles ont été retirés et Savebite est suspendu sans
effacer sa base. La stack ELK est configurée pour Minikube avec des limites
de ressources; son démarrage et les captures restent à réaliser lorsque la
mémoire disponible sera suffisante.
