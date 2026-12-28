# Lab 3 : Déléguer au support

<img src="../images/lab-3.webp" width="180" alt="">

Nadia, au support, doit remettre des mots de passe. Elle ne doit pas devenir administratrice pour autant.

[Faire ce lab sur le site, avec les cases à cocher](https://jorel-labs.github.io/inside-iam-active-directory/lab-3/)

Durée : 30 min. Avant : Lab 2

## 1. Préparer

1. Sur le serveur :
   ```
   samba-tool group add GG_Support --groupou="OU=Groupes,OU=Entreprise"
   samba-tool group addmembers GG_Support nadia
   samba-tool user create adm-victor Admin-Victor-2027 --userou="OU=Administrateurs,OU=Entreprise"
   samba-tool group addmembers "Domain Admins" adm-victor
   ```

**Tu dois obtenir :** Victor a maintenant deux comptes : `victor` pour travailler, `adm-victor` pour administrer.

## 2. Constater le refus

1. Sur le serveur, avec l’identité de Nadia :
   ```
   samba-tool user setpassword karim --newpassword=Nouveau-Karim-2027 \
     -H ldap://dc1.entreprise.test -U nadia%Bienvenue-2027
   ```

**Tu dois obtenir :** « insufficient access rights ».

<details><summary>Bon à savoir, ou si ça bloque</summary>

Avec `-H` et `-U`, la commande passe par le réseau et respecte les droits de Nadia. Sans eux, tu agis comme administrateur du serveur.

</details>

## 3. Écrire la délégation

1. Le numéro du groupe, puis la règle :
   ```
   SID=$(chercher "(sAMAccountName=GG_Support)" objectSid | sed -n "s/^objectSid: //p")
   echo $SID
   samba-tool dsacl set --objectdn="OU=Personnes,OU=Entreprise,DC=entreprise,DC=test" \
     --sddl="(OA;CIIO;CR;00299570-246d-11d0-a768-00aa006e0529;bf967aba-0de6-11d0-a285-00aa003049e2;$SID)(OA;CIIO;WP;bf967a0a-0de6-11d0-a285-00aa003049e2;bf967aba-0de6-11d0-a285-00aa003049e2;$SID)"
   ```

**Tu dois obtenir :** La longue liste des droits de l’OU s’affiche.

<details><summary>Bon à savoir, ou si ça bloque</summary>

Le premier morceau autorise à remettre un mot de passe. Le second permet d’exiger un changement à la prochaine connexion. Les deux ne valent que pour les comptes de l’OU Personnes.

</details>

## 4. Essayer à nouveau

1. Relance la commande de l’étape 2. Puis sur l’administrateur :
   ```
   samba-tool user setpassword adm-victor --newpassword=Nouveau-Mdp-2027 \
     -H ldap://dc1.entreprise.test -U nadia%Bienvenue-2027
   ```

**Tu dois obtenir :** « Changed password OK » pour Karim. Toujours refusé pour `adm-victor`.

## Vérifie ton travail

```bash
./labo ad 3
```

## La même chose sur un vrai Windows

Clic droit sur l’OU, **Déléguer le contrôle**, choisis le groupe, puis « Réinitialiser les mots de passe ». L’assistant écrit la même règle que toi.

## Explique-le avec tes mots

<details><summary>Que se passerait-il si adm-victor était dans l’OU Personnes ?</summary>

Windows protège certains comptes sensibles, mais pas tous. Nadia pourrait remettre le mot de passe d’un compte puissant, puis s’en servir. C’est un chemin d’attaque très connu : on sépare donc les rangements.

</details>

<details><summary>Que vérifie Nadia avant de remettre un mot de passe ?</summary>

Que c’est bien Karim qui appelle. Joue la [matinée au support](https://jorel-labs.github.io/inside-iam/) pour t’entraîner.

</details>

[Tous les labs](README.md) · [Lab suivant](04-comprendre-kerberos.md)
