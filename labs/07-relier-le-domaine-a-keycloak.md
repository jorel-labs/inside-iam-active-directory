# Lab 7 : Relier le domaine à Keycloak

<img src="../images/lab-7.webp" width="180" alt="">

Les salariés ouvrent les applis web avec leur mot de passe Windows. Keycloak lit AD, sans jamais le modifier.

[Faire ce lab sur le site, avec les cases à cocher](https://jorel-labs.github.io/inside-iam-active-directory/lab-7/)

Durée : 40 min. Avant : Lab 5

## 1. Préparer Keycloak

1. Dans le terminal du Codespace :
   ```
   ./labo ad relier
   ```

**Tu dois obtenir :** « Domaine bureau prêt ».

<details><summary>Bon à savoir, ou si ça bloque</summary>

Cette commande donne à Keycloak le certificat de l’autorité du domaine, puis crée un domaine Keycloak vide, séparé de tes autres labs.

</details>

## 2. Créer un compte de lecture

1. Sur le serveur :
   ```
   samba-tool user create svc-keycloak Lecture-Keycloak-Labo-2027 --userou="OU=Services,OU=Entreprise"
   ```

**Tu dois obtenir :** Un compte ordinaire. Dans AD, cela suffit pour lire.

<details><summary>Bon à savoir, ou si ça bloque</summary>

On demande souvent un compte administrateur « pour que ça marche ». Il n’y en a pas besoin.

</details>

## 3. Déclarer l’annuaire

1. Console Keycloak, domaine **bureau**, **User federation**, **Add LDAP providers**.
2. **UI display name** : `ad`. **Vendor** : **Active Directory**.
3. **Connection URL** : `ldaps://dc1.entreprise.test:636`. Clique sur **Test connection**.
4. **Bind DN** : `svc-keycloak@entreprise.test`. **Bind credentials** : `Lecture-Keycloak-Labo-2027`. Clique sur **Test authentication**.

**Tu dois obtenir :** Les deux tests sont verts.

<details><summary>Bon à savoir, ou si ça bloque</summary>

Test de connexion rouge : vérifie `ldaps`, et le nom complet du serveur. Le certificat porte ce nom, pas `dc1` tout court.

</details>

## 4. Dire où chercher

1. **Edit mode** : **READ_ONLY**.
2. **Users DN** : `OU=Personnes,OU=Entreprise,DC=entreprise,DC=test`.
3. **Username LDAP attribute** : remplace `cn` par `sAMAccountName`. **Save**.

**Tu dois obtenir :** La liaison est enregistrée.

<details><summary>Bon à savoir, ou si ça bloque</summary>

Avec `cn`, Awa devrait taper « Awa Exemple » pour se connecter. C’est l’erreur la plus courante.

</details>

## 5. Faire venir les groupes

1. Ouvre `ad`, onglet **Mappers**, **Add mapper**. Name : `groupes`. Mapper type : **group-ldap-mapper**.
2. **LDAP Groups DN** : `OU=Groupes,OU=Entreprise,DC=entreprise,DC=test`. **Mode** : **READ_ONLY**. **Save**.

**Tu dois obtenir :** Le mapper est dans la liste.

## 6. Essayer

1. Dans le terminal du Codespace :
   ```
   ./labo ad connecter awa Bienvenue-2027
   ```
2. Sur le serveur, `samba-tool user disable awa`, puis réessaie. Remets-la ensuite : `samba-tool user enable awa`.

**Tu dois obtenir :** Awa entre, avec son groupe GG_Compta. Désactivée dans AD, elle est refusée tout de suite.

## Vérifie ton travail

```bash
./labo ad 7
```

## Explique-le avec tes mots

<details><summary>Où est vérifié le mot de passe ?</summary>

Dans AD. Keycloak le reçoit, le présente à AD et ne le garde pas. Sur un poste du domaine, on peut aller plus loin : le ticket Kerberos remplace la saisie.

</details>

<details><summary>Awa est désactivée dans AD. Sa session web ouverte se ferme-t-elle ?</summary>

Pas forcément tout de suite. AD bloque les nouvelles connexions. Il faut aussi fermer les sessions, comme dans l’exercice du départ d’Awa.

</details>

[Tous les labs](README.md) · [Lab suivant](08-defi-le-vieux-domaine.md)
