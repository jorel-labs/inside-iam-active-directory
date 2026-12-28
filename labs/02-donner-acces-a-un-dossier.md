# Lab 2 : Donner accès à un dossier

<img src="../images/lab-2.webp" width="180" alt="">

La compta doit écrire dans son dossier partagé. Les autres ne doivent même pas l’ouvrir.

[Faire ce lab sur le site, avec les cases à cocher](https://jorel-labs.github.io/inside-iam-active-directory/lab-2/)

Durée : 35 min. Avant : Lab 1

## 1. Créer le groupe des personnes

1. Lance :
   ```
   samba-tool group add GG_Compta --groupou="OU=Groupes,OU=Entreprise"
   samba-tool group addmembers GG_Compta awa,salma,victor
   ```

**Tu dois obtenir :** « Added members to group GG_Compta ».

## 2. Créer le groupe du droit

1. Lance :
   ```
   samba-tool group add DL_Compta_Ecriture --group-scope=Domain --groupou="OU=Groupes,OU=Entreprise"
   samba-tool group addmembers DL_Compta_Ecriture GG_Compta
   ```

**Tu dois obtenir :** Un groupe dans un groupe.

<details><summary>Bon à savoir, ou si ça bloque</summary>

`GG` dit **qui** : les gens de la compta. `DL` dit **quoi** : écrire dans ce dossier. Le nom du groupe suffit alors à comprendre le droit. Microsoft appelle cette méthode AGDLP.

</details>

## 3. Regarder les droits du dossier

1. Lance :
   ```
   smbcacls //dc1.entreprise.test/dossiers Compta -U Administrator%Admin-Labo-2027
   ```

**Tu dois obtenir :** Une ligne **Everyone** avec FULL : tout le monde peut tout faire.

## 4. Les remplacer

1. Lance :
   ```
   smbcacls //dc1.entreprise.test/dossiers Compta -U Administrator%Admin-Labo-2027 \
     -S "ACL:ENTREPRISE\Domain Admins:ALLOWED/OI|CI/FULL,ACL:ENTREPRISE\DL_Compta_Ecriture:ALLOWED/OI|CI/CHANGE"
   ```

**Tu dois obtenir :** Relance la commande précédente : il ne reste que deux lignes.

<details><summary>Bon à savoir, ou si ça bloque</summary>

`OI|CI` veut dire « ce droit vaut aussi pour les fichiers et dossiers à l’intérieur ». `CHANGE` permet d’écrire, pas de changer les droits.

</details>

## 5. Essayer

1. Sur le poste :
   ```
   smbclient //dc1.entreprise.test/dossiers -U awa%Bienvenue-2027 -c "cd Compta; ls"
   ```
2. Lance :
   ```
   smbclient //dc1.entreprise.test/dossiers -U karim%Bienvenue-2027 -c "cd Compta; ls"
   ```

**Tu dois obtenir :** Awa voit `budget.txt`. Karim reçoit `NT_STATUS_ACCESS_DENIED`.

## Vérifie ton travail

```bash
./labo ad 2
```

## La même chose sur un vrai Windows

Clic droit sur le dossier, **Propriétés**, **Sécurité**. En PowerShell : `New-ADGroup`, `Add-ADGroupMember` et `Set-Acl`. Les groupes, eux, se construisent exactement pareil.

## Explique-le avec tes mots

<details><summary>Victor passe aux RH. Combien d’endroits faut-il modifier ?</summary>

Un seul : le groupe GG_Compta. Si son nom était écrit sur chaque dossier, il faudrait tous les retrouver.

</details>

<details><summary>Victor garde l’accès après son retrait du groupe. Pourquoi ?</summary>

Ses groupes sont inscrits dans sa session au moment où il se connecte. Il doit fermer sa session Windows et la rouvrir. C’est une réponse que le support donne chaque semaine.

</details>

[Tous les labs](README.md) · [Lab suivant](03-deleguer-au-support.md)
