# Lab 1 : Ranger et créer les personnes

<img src="../images/lab-1.webp" width="180" alt="">

Le domaine est vide. Tu crées les rangements, puis sept personnes.

[Faire ce lab sur le site, avec les cases à cocher](https://jorel-labs.github.io/inside-iam-active-directory/lab-1/)

Durée : 30 min. Avant : Lab 0

## 1. Créer les rangements

1. Sur le serveur :
   ```
   samba-tool ou create "OU=Entreprise"
   for i in Personnes Groupes Services Administrateurs; do
     samba-tool ou create "OU=$i,OU=Entreprise"
   done
   ```

**Tu dois obtenir :** Cinq fois « Added ou ».

<details><summary>Bon à savoir, ou si ça bloque</summary>

Les administrateurs ont leur propre rangement. Au lab 3, c’est ce qui les protégera.

</details>

## 2. Créer Awa

1. Lance :
   ```
   samba-tool user create awa Bienvenue-2027 \
     --given-name=Awa --surname=Exemple --department=Compta \
     --mail-address=awa@entreprise.test \
     --userou="OU=Personnes,OU=Entreprise"
   ```

**Tu dois obtenir :** « User 'awa' added successfully ».

<details><summary>Bon à savoir, ou si ça bloque</summary>

Sans `--userou`, le compte tombe dans `CN=Users`, un fourre-tout où l’on ne peut pas appliquer de stratégie de groupe.

</details>

## 3. Créer les autres d’un coup

1. Regarde le fichier : `cat /ad/personnes.csv`. Puis :
   ```
   while IFS=";" read -r u p n s; do
     samba-tool user create "$u" Bienvenue-2027 --given-name="$p" --surname="$n" \
       --department="$s" --mail-address="$u@entreprise.test" \
       --userou="OU=Personnes,OU=Entreprise" </dev/null
   done < /ad/personnes.csv
   ```

**Tu dois obtenir :** Six personnes de plus.

## 4. Chercher

1. Lance :
   ```
   chercher "(department=Compta)" sAMAccountName
   ```

**Tu dois obtenir :** Awa, Salma et Victor.

<details><summary>Bon à savoir, ou si ça bloque</summary>

`chercher` est un raccourci du labo pour une recherche LDAP. Les filtres sont ceux des [labs OpenLDAP](https://jorel-labs.github.io/inside-iam-openldap/).

</details>

## Vérifie ton travail

```bash
./labo ad 1
```

## La même chose sur un vrai Windows

```
New-ADOrganizationalUnit -Name "Personnes" -Path "OU=Entreprise,DC=entreprise,DC=test"
Import-Csv personnes.csv -Delimiter ";" | ForEach-Object { New-ADUser … }
Get-ADUser -Filter 'Department -eq "Compta"'
```

## Explique-le avec tes mots

<details><summary>Pourquoi ne pas ranger par service, avec une OU Compta et une OU RH ?</summary>

À chaque mobilité, il faudrait déplacer le compte. On range selon la façon d’administrer, et on gère les services avec des groupes.

</details>

[Tous les labs](README.md) · [Lab suivant](02-donner-acces-a-un-dossier.md)
