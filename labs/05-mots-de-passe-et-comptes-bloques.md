# Lab 5 : Mots de passe et comptes bloqués

<img src="../images/lab-5.webp" width="180" alt="">

Fixer une règle pour tous, une plus stricte pour les administrateurs, et traiter le ticket le plus fréquent du support.

[Faire ce lab sur le site, avec les cases à cocher](https://jorel-labs.github.io/inside-iam-active-directory/lab-5/)

Durée : 30 min. Avant : Lab 4

## 1. Regarder la règle actuelle

1. Sur le serveur :
   ```
   samba-tool domain passwordsettings show
   ```

**Tu dois obtenir :** Sept caractères, et aucun blocage : on peut essayer des mots de passe à l’infini.

## 2. La changer

1. Lance :
   ```
   samba-tool domain passwordsettings set --min-pwd-length=12 \
     --account-lockout-threshold=5 --account-lockout-duration=15 --reset-account-lockout-after=15
   ```

**Tu dois obtenir :** « All changes applied successfully! »

## 3. Être plus strict avec les administrateurs

1. Lance :
   ```
   samba-tool domain passwordsettings pso create PSO_Admins 1 --min-pwd-length=16 --account-lockout-threshold=3
   samba-tool domain passwordsettings pso apply PSO_Admins "Domain Admins"
   ```
2. Lance :
   ```
   samba-tool domain passwordsettings pso show-user adm-victor
   ```

**Tu dois obtenir :** Seize caractères pour `adm-victor`.

<details><summary>Bon à savoir, ou si ça bloque</summary>

Un PSO est une règle qui vise un groupe. Le chiffre `1` donne la priorité quand plusieurs règles visent la même personne.

</details>

## 4. Bloquer Hugo

1. Sur le poste :
   ```
   for i in 1 2 3 4 5; do echo faux | kinit hugo; done
   ```
2. Puis `kinit hugo` avec le bon mot de passe.

**Tu dois obtenir :** « Client’s credentials have been revoked ». Le bon mot de passe ne suffit plus.

## 5. Traiter le ticket

1. Sur le serveur :
   ```
   chercher "(lockoutTime>=1)" sAMAccountName badPwdCount
   ```
2. Lance :
   ```
   samba-tool user unlock hugo
   ```

**Tu dois obtenir :** Hugo entre à nouveau.

<details><summary>Bon à savoir, ou si ça bloque</summary>

Il se rebloque dix minutes plus tard ? Un appareil garde son ancien mot de passe : téléphone, lecteur réseau, tâche planifiée. Cherche la source avant de débloquer une troisième fois.

</details>

## Vérifie ton travail

```bash
./labo ad 5
```

## La même chose sur un vrai Windows

```
Search-ADAccount -LockedOut
Unlock-ADAccount hugo
Set-ADDefaultDomainPasswordPolicy …
New-ADFineGrainedPasswordPolicy …
```
Sur le contrôleur, l’événement 4740 donne le nom du poste qui a provoqué le blocage.

## Explique-le avec tes mots

<details><summary>Faut-il encore obliger à changer de mot de passe tous les 42 jours ?</summary>

Le NIST le déconseille : les gens ajoutent un chiffre à la fin. On demande un mot de passe long, on ajoute la MFA, et on fait changer en cas de doute.

</details>

[Tous les labs](README.md) · [Lab suivant](06-remettre-de-l-ordre-dans-les-comptes-de-service.md)
