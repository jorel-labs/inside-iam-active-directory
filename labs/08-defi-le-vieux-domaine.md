# Lab 8 : Défi : le vieux domaine

<img src="../images/lab-8.webp" width="180" alt="">

Tu arrives dans une entreprise. L’AD a quinze ans, l’ancien administrateur est parti, et un audit commence lundi.

[Faire ce lab sur le site, avec les cases à cocher](https://jorel-labs.github.io/inside-iam-active-directory/lab-8/)

Durée : 75 min

## 1. Installer le domaine

1. Lance :
   ```
   ./labo ad abimer
   ```

**Tu dois obtenir :** « Le vieux domaine est en place. »

<details><summary>Indice</summary>

Cette commande efface le travail des labs précédents dans ce domaine.

</details>

## 2. Regarder sans toucher

1. Qui ne s’est pas connecté depuis longtemps ?
2. Qui peut administrer le domaine, directement ou par un groupe ?
3. Un compte accepte-t-il un mot de passe vide ? Un mot de passe traîne-t-il quelque part en clair ?
4. Qui peut remettre les mots de passe des salariés ?
5. Que vaut la politique de mots de passe ?

**Tu dois obtenir :** Une liste d’au moins sept problèmes, écrite avant la première correction.

<details><summary>Indice</summary>

Les filtres utiles :
```
chercher "(&(objectCategory=person)(lastLogonTimestamp<=134000000000000000))"
chercher "(&(objectCategory=person)(userAccountControl:1.2.840.113556.1.4.803:=32))"
chercher "(description=*)" sAMAccountName description
samba-tool dsacl get --objectdn="OU=Personnes,OU=Entreprise,DC=entreprise,DC=test" | tr "(" "\n" | grep 00299570
```
`DU` veut dire « tous les utilisateurs du domaine ».

</details>

## 3. Corriger

1. Commence par le plus dangereux. Désactive, ne supprime pas.
2. Personne ne doit être bloqué lundi matin.

**Tu dois obtenir :** La vérification passe.

<details><summary>Indice</summary>

Le drapeau « mot de passe vide » vaut 32. Un compte désactivé et propre vaut 514 dans `userAccountControl`, à modifier avec `ldbmodify` comme au lab 6. Pour retirer une règle : `samba-tool dsacl delete` avec le même texte entre parenthèses.

</details>

## 4. Présenter à l’auditeur

1. Une page : ce que tu as trouvé, classé par risque. Ce qui est corrigé. Ce qui reste, avec un nom et une date.

**Tu dois obtenir :** L’auditeur sait en deux minutes si la situation est tenue.

## Vérifie ton travail

```bash
./labo ad 8
```

## Et après ?

<details><summary>Dans quel ordre as-tu corrigé ?</summary>

D’abord ce qui donne le contrôle du domaine : le groupe Imprimantes dans Domain Admins et le mot de passe écrit dans une description. Puis la délégation à tout le monde. Les comptes dormants viennent après.

</details>

<details><summary>Quels outils font cet état des lieux sur un vrai AD ?</summary>

PingCastle et Purple Knight donnent une note et une liste d’actions. À lancer seulement avec l’accord écrit de l’entreprise. Vérifie aussi leurs conditions d’utilisation si tu travailles pour un client.

</details>

[Tous les labs](README.md)
