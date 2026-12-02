# Rapport — Lab 4 : ConfigMaps et Secrets

> `admin` est une valeur d'exercice et le mot de passe de démonstration est
> vide. Base64 est un encodage, pas un chiffrement.

## Objectifs

- Créer une ConfigMap et un Secret à partir d'un chart Helm.
- Injecter les données dans des Pods avec trois méthodes.
- Vérifier les logs et décoder une valeur d'exemple.

## 1. Chart, ConfigMap et Secret

Chart : `tp-config/`  
ConfigMap : `tp-config-config`  
Secret : `tp-config-secret`

Commandes de validation et d'installation :

```text
helm lint .\tp-config
helm template tp-config .\tp-config -n lab-4-config
kubectl create namespace lab-4-config --dry-run=client -o yaml | kubectl apply -f -
helm install tp-config .\tp-config -n lab-4-config --wait --timeout 180s
```

Résultat observé : chart valide, release `tp-config` déployée; les trois
Deployments ont chacun un Pod `1/1` Ready. Le Secret et la ConfigMap sont créés.
Le chart est actuellement à la révision 2 : la durée des processus de
démonstration a été prolongée pour éviter qu'ils s'arrêtent avant les captures.

**Capture 1 — Lint et ressources créées :**  
Enregistrer sous `captures/01-chart-config-secret.png`.

![Chart, ConfigMap et Secret](captures/01-chart-config-secret.png)

## 2. Injection par variables d'environnement

Commande :

```text
kubectl logs deployment/tp-config-env -n lab-4-config
```

Résultat observé :

```text
USER=admin, PASS=, COLOR=yellow
```

**Capture 2 — Variables d'environnement :**  
Enregistrer sous `captures/02-env.png` après avoir repris la capture avec les
valeurs actuelles. La capture antérieure contient une valeur de démonstration
et un chemin Windows; elle est exclue du dépôt.

## 3. Injection par volume et par arguments

Commandes :

```text
kubectl logs deployment/tp-config-volume -n lab-4-config
kubectl logs deployment/tp-config-args -n lab-4-config
```

Résultats observés :

```text
Volume : app.name=myapp et app.env=dev.
Arguments : Running with user=admin and color=yellow.
```

**Capture 3 — ConfigMap monté comme fichier :**  
Enregistrer sous `captures/03-volume.png`.

![Injection par volume](captures/03-volume.png)

**Capture 4 — Secret et ConfigMap montés, utilisés par les arguments :**  
Enregistrer sous `captures/04-args.png`.

![Injection par arguments](captures/04-args.png)

## 4. Lire une valeur du Secret

Décodage de la clé `username` :

```text
Résultat observé : admin
```

**Capture 5 — Décodage de la valeur de démonstration :**  
Enregistrer sous `captures/05-secret-decode.png`. Ne pas capturer ni partager
le mot de passe.

![Décodage du nom d'utilisateur](captures/05-secret-decode.png)

## Bilan

**Différence entre ConfigMap et Secret :**  
La ConfigMap stocke les paramètres non sensibles (`app.properties`, couleur).
Le Secret stocke les clés de démonstration `username` et `password`.

**Différence entre les trois méthodes d'injection :**  
Les variables d'environnement conviennent aux valeurs simples lues par le
processus; le volume rend les données disponibles comme fichiers; les arguments
permettent à une commande de lire directement les fichiers montés.

**Limite de Base64 pour protéger un Secret :**  
Base64 est réversible et ne chiffre pas la donnée. Les valeurs d'exercice sont
également visibles dans les valeurs Helm et potentiellement dans l'historique
de release; ne pas utiliser cette méthode pour un vrai mot de passe.

**Difficultés rencontrées et solution :**  
Aucune difficulté bloquante. Les trois Deployments sont devenus Ready et leurs
logs ont confirmé la lecture de la ConfigMap et du Secret.

**Conclusion :**  
Le chart Helm a créé les objets ConfigMap et Secret et démontré les trois
méthodes d'injection. Le nom d'utilisateur décodé est `admin`; la leçon
importante est que l'encodage Base64 ne protège pas un Secret.
