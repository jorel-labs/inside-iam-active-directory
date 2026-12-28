# Lab 6 : Remettre de l’ordre dans les comptes de service

<img src="../images/lab-6.webp" width="180" alt="">

Des robots tournent avec de vieux comptes, parfois administrateurs. Tu fais l’inventaire et tu réduis le risque.

[Faire ce lab sur le site, avec les cases à cocher](https://jorel-labs.github.io/inside-iam-active-directory/lab-6/)

Durée : 40 min. Avant : Lab 5

## 1. Installer la scène

1. Dans le terminal du Codespace :
   ```
   ./labo ad services
   ```

**Tu dois obtenir :** Trois noms, et personne ne sait ce qu’ils ont comme droits.

## 2. Faire l’inventaire

1. Sur le serveur, tous les comptes qui portent un service :
   ```
   chercher "(&(objectCategory=person)(servicePrincipalName=*))" sAMAccountName description memberOf
   ```
2. Puis les administrateurs, même cachés dans un groupe :
   ```
   chercher "(&(objectCategory=person)(memberOf:1.2.840.113556.1.4.1941:=CN=Domain Admins,CN=Users,DC=entreprise,DC=test))"
   ```

**Tu dois obtenir :** `svc-copie` est administrateur du domaine.

<details><summary>Bon à savoir, ou si ça bloque</summary>

Le long nombre dans le filtre veut dire « suis aussi les groupes dans les groupes ».

</details>

## 3. Lui retirer ce pouvoir

1. Lance :
   ```
   samba-tool group removemembers "Domain Admins" svc-copie
   ```

**Tu dois obtenir :** Il ne reste que des comptes d’administration.

<details><summary>Bon à savoir, ou si ça bloque</summary>

En vrai, on cherche d’abord ce que la sauvegarde utilise, on lui donne juste ces droits, puis on retire le reste un jour calme.

</details>

## 4. Voir le chiffrement faible

1. Sur le poste, après `kinit awa` :
   ```
   kvno BACKUP/copie.entreprise.test; klist -e
   ```

**Tu dois obtenir :** Le ticket de `svc-copie` affiche **arcfour-hmac**, c’est-à-dire RC4.

<details><summary>Bon à savoir, ou si ça bloque</summary>

N’importe quel salarié peut demander ce ticket, l’emporter, et chercher le mot de passe hors ligne. Avec RC4 et un mot de passe court, c’est rapide. L’attaque s’appelle le Kerberoasting.

</details>

## 5. Passer en AES, avec un vrai mot de passe

1. Sur le serveur, pour chacun des trois comptes. Exemple avec `svc-copie` :
   ```
   ldbmodify -H $SAM <<FIN
   dn: CN=svc-copie,OU=Services,OU=Entreprise,DC=entreprise,DC=test
   changetype: modify
   replace: msDS-SupportedEncryptionTypes
   msDS-SupportedEncryptionTypes: 24
   -
   replace: description
   description: Sauvegarde. Responsable : Victor
   FIN
   samba-tool user setpassword svc-copie --random-password
   ```

**Tu dois obtenir :** Refais `kdestroy`, `kinit awa`, puis `kvno` : le ticket est en **aes256**.

<details><summary>Bon à savoir, ou si ça bloque</summary>

L’ordre compte : la clé AES est fabriquée au moment où l’on pose le mot de passe. `24` veut dire AES 128 et AES 256.

</details>

## Vérifie ton travail

```bash
./labo ad 6
```

## La même chose sur un vrai Windows

Cherche d’abord à utiliser un **gMSA** : Windows choisit un mot de passe de 240 caractères et le change tout seul.
```
New-ADServiceAccount svc-copie -DNSHostName copie.entreprise.test …
Set-ADUser svc-scan -KerberosEncryptionType AES128,AES256
```

## Explique-le avec tes mots

<details><summary>Tu changes le mot de passe d’un compte de service. Que peut-il casser ?</summary>

Chaque serveur, tâche planifiée ou appli où l’ancien est écrit. On liste donc les usages avant, et on prépare le retour en arrière. Un coffre, comme dans les [labs PAM](https://jorel-labs.github.io/inside-iam-pam/), évite de recommencer à la main.

</details>

[Tous les labs](README.md) · [Lab suivant](07-relier-le-domaine-a-keycloak.md)
