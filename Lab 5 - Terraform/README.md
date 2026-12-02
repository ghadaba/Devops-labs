# Lab 5 — Terraform sans cloud

Ce TP regroupe cinq exercices autonomes : création d'un fichier local,
conteneur Docker, déploiement sur kind, module réutilisable et backend d'état
local. Aucun compte ni ressource cloud n'est nécessaire.

## Prérequis

- PowerShell, Terraform (>= 1.5) et Docker Desktop démarré.
- `kubectl` et **kind** sont nécessaires uniquement pour `03-kind-k8s`.
- Les providers Terraform sont téléchargés lors de `terraform init`.

Vérifier les outils :

```powershell
terraform --version
docker --version
kind version
kubectl version --client
```

Sur cette machine, Terraform, Docker et kubectl sont présents; kind n'est pas
installé. L'exercice Kubernetes peut être préparé, mais il faudra installer
kind avant de l'exécuter. Ne pas remplacer cette étape par le contexte
Minikube : le TP demande un cluster kind distinct. Voir la
[documentation officielle d'installation de kind](https://kind.sigs.k8s.io/docs/user/quick-start/#installation).

Sous Windows, le guide officiel propose WinGet :

```powershell
winget install Kubernetes.kind
```

Après l'installation, ferme et rouvre PowerShell, puis confirme que la
commande est disponible avec `kind version`.

Si WinGet confirme l'installation mais que PowerShell ne trouve toujours pas
la commande, ajoute le dossier d'installation au `PATH` de la session en
cours :

```powershell
$kindDir = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages\Kubernetes.kind_Microsoft.Winget.Source_8wekyb3d8bbwe'
$env:Path = "$kindDir;$env:Path"
kind version
```

Cette modification du `PATH` ne vaut que pour la fenêtre PowerShell en cours.

## 1. Hello World avec le provider local

```powershell
Set-Location 'C:\Users\balii\OneDrive\Desktop\devops labs\Lab 5 - Terraform\01-hello-world'
terraform init
terraform plan
terraform apply -auto-approve
Get-Content .\hello.txt
terraform destroy -auto-approve
```

Le fichier généré affiche `Bonjour depuis Terraform !`.

## 2. Nginx dans Docker

Le TP expose le conteneur sur le port 8080. Sur cette machine, ce port est
déjà occupé par un transfert `kubectl`; ne l'arrête pas pour ce TP. Utiliser
8081 à la place :

```powershell
Set-Location 'C:\Users\balii\OneDrive\Desktop\devops labs\Lab 5 - Terraform\02-docker-nginx'
terraform init
terraform plan -var="external_port=8081"
terraform apply -auto-approve -var="external_port=8081"
curl.exe --retry 10 --retry-all-errors --retry-delay 2 --fail --show-error http://localhost:8081
terraform output nginx_url
terraform destroy -auto-approve -var="external_port=8081"
```

Si le port 8080 est libre lors d'une exécution ultérieure, omettre
`-var="external_port=8081"` pour reprendre la valeur par défaut du TP.

## 3. Nginx sur un cluster kind

À exécuter seulement après installation et vérification de kind :

```powershell
kind create cluster --name tf-lab
kubectl cluster-info --context kind-tf-lab
Set-Location 'C:\Users\balii\OneDrive\Desktop\devops labs\Lab 5 - Terraform\03-kind-k8s'
terraform init
terraform plan
terraform apply -auto-approve
kubectl get deployments,pods
terraform destroy -auto-approve
kind delete cluster --name tf-lab
```

kind change le contexte kubectl courant à `kind-tf-lab` lors de la création.
Vérifier le contexte avant d'appliquer Terraform. Ne pas exécuter `kind delete`
si le cluster contient des données à conserver.

## 4. Module et variables

```powershell
Set-Location 'C:\Users\balii\OneDrive\Desktop\devops labs\Lab 5 - Terraform\04-modules'
terraform init
terraform plan
terraform apply -auto-approve
Get-ChildItem .\*.html
Get-Content .\index.html
terraform output generated_file
terraform destroy -auto-approve
```

Le module `modules/static-web` produit `index.html` dans le dossier du TP.

## 5. Backend local partagé

Le dossier `shared-state` est déjà présent à côté de `05-state-backend`.
Lancer les commandes depuis `05-state-backend` :

```powershell
Set-Location 'C:\Users\balii\OneDrive\Desktop\devops labs\Lab 5 - Terraform\05-state-backend'
terraform init
terraform plan
terraform apply -auto-approve
terraform output pet_name
Test-Path ..\shared-state\terraform.tfstate
terraform show
```

Pour simuler un second terminal, exécuter `terraform show` depuis ce même
dossier dans une autre fenêtre PowerShell. Les deux commandes lisent le même
fichier d'état. Nettoyer l'exercice avec :

```powershell
terraform destroy -auto-approve
```

Le fichier d'état reste après `destroy` et ne contient alors plus la ressource.
Il est ignoré par Git; ne pas le partager, car l'état peut contenir des données
sensibles. Le backend local utilise le verrouillage du système de fichiers,
mais un fichier local n'est pas un backend distant robuste pour le travail
collaboratif. Il ne crée pas de lien symbolique vers le fichier d'état.

## Nettoyage

Pour chaque TP, lancer `terraform destroy -auto-approve` depuis son propre
dossier avant de supprimer ses ressources. Le TP Docker ne supprime que son
conteneur et son image gérés par Terraform; le TP kind ne supprime que le
cluster `tf-lab` nommé ci-dessus. Éviter `docker system prune` : cette commande
peut supprimer des ressources Docker sans rapport avec le TP.
