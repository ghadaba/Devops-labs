# Rapport — Lab 5 : Terraform


## Objectifs

- Générer un fichier avec le provider `local`.
- Gérer un conteneur Docker avec Terraform.
- Déployer deux réplicas Nginx sur kind.
- Factoriser la création d'une page HTML dans un module.
- Enregistrer l'état Terraform dans un fichier local partagé par deux
  exécutions.

## 1. Hello World — provider local

Le fichier `01-hello-world/main.tf` déclare une ressource `local_file`.
Après `terraform apply`, `hello.txt` contient :

```text
Bonjour depuis Terraform !
```

**Capture 1 — Plan, application et contenu du fichier :**  
Enregistrer sous `captures/01-hello-world.png`.

![Hello World](captures/01-hello-world.png)

**Vérification effectuée :** application réussie; le contenu affiché était
`Bonjour depuis Terraform !`. `terraform destroy` a supprimé le fichier.

## 2. Conteneur Nginx — provider Docker

Le fichier `02-docker-nginx/main.tf` crée l'image Nginx et un conteneur
`nginx-terraform`. Le port local est configurable. Le port 8080 était déjà
utilisé par un transfert kubectl; pour éviter d'interrompre ce service, le test
est prévu sur le port 8081.

Commande de test :

```powershell
curl.exe http://localhost:8081
```

**Résultat observé :** conteneur démarré, réponse HTTP 200 sur
`http://localhost:8081`, puis conteneur et image supprimés par
`terraform destroy`.

**Capture 2 — Conteneur et réponse HTTP :**  
Enregistrer sous `captures/02-docker-nginx.png`.

![Nginx dans Docker](captures/02-docker-nginx.png)

## 3. Kubernetes local — kind

Le fichier `03-kind-k8s/main.tf` décrit un Deployment Nginx à deux réplicas.
`kubectl` est présent, mais `kind` n'est pas installé dans l'environnement
vérifié. Le cluster et le déploiement restent donc à exécuter.

**Résultat observé :** `terraform init` et `terraform validate` réussis.
L'application sur cluster reste à faire après installation de kind; le
Deployment n'a pas été créé dans Minikube.

**Capture 3 — Cluster kind et Deployment Nginx :**  
Enregistrer sous `captures/03-kind-k8s.png`.

![Déploiement sur kind](captures/03-kind-k8s.png)

## 4. Modules et variables

Le module `04-modules/modules/static-web` reçoit un nom de fichier, un titre
et un contenu facultatif. Le module écrit `index.html` à la racine du dossier
de l'exercice.

**Résultat observé :** `terraform apply` a créé `index.html`, avec le titre
`Bienvenue dans le module`; la sortie `generated_file` a confirmé son chemin.
`terraform destroy` a supprimé le fichier.

**Capture 4 — Module et fichier généré :**  
Enregistrer sous `captures/04-modules.png`.

![Module static-web](captures/04-modules.png)

## 5. Backend d'état local

Le provider `random` génère un nom de deux mots. Le bloc `backend "local"`
enregistre l'état dans `shared-state/terraform.tfstate`, à côté du dossier
`05-state-backend`.

Le backend local utilise le verrouillage système pour le fichier, mais il
n'est pas un backend distant de collaboration. Le fichier d'état n'est pas
chiffré par ce TP et doit rester local.

**Résultat observé :** `terraform output pet_name` a retourné
`careful-locust`; `shared-state/terraform.tfstate` existait bien. Après
`terraform destroy`, le fichier d'état est resté présent et ne contenait plus
de ressource.

**Capture 5 — État partagé et sortie du nom :**  
Enregistrer sous `captures/05-state-backend.png`.

![Backend local](captures/05-state-backend.png)

## Bilan

**Quel est le rôle de l'état Terraform ?**  
Il mémorise les ressources que Terraform gère et associe leur configuration
aux objets créés. Le fichier d'état doit être protégé, car il peut contenir
des informations sensibles.

**Quelle différence entre module et provider ?**  
Un provider permet à Terraform de communiquer avec une plateforme ou une API;
un module regroupe des ressources et des variables pour réutiliser une
configuration.

**Limite du backend local pour le travail à plusieurs :**  
Le partage d'un fichier local ne remplace pas un backend distant avec accès
contrôlé et sauvegardes. Éviter les accès concurrents sur des emplacements
réseau non adaptés.

**Conclusion :**  
Ces exercices montrent que Terraform peut gérer des fichiers locaux, des
conteneurs et des ressources Kubernetes sans compte cloud. Les exercices
kind et les tests d'exécution doivent être complétés dans un environnement
où kind est installé.
