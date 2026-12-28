# Lab 0 : Ouvrir le domaine

Démarrer un domaine Active Directory rien qu’à toi, et comprendre les mots de base.

[Faire ce lab sur le site, avec les cases à cocher](https://jorel-labs.github.io/inside-iam-active-directory/lab-0/)

Durée : 10 min

## 1. Démarrer

1. Sur la page de ce dépôt : bouton vert **Code**, onglet **Codespaces**, **Create codespace on main**. Attends que le terminal soit prêt.
2. Dans le terminal :
   ```
   ./labo ad demarrer
   ```

**Tu dois obtenir :** « Domaine entreprise.test prêt ».

<details><summary>Bon à savoir, ou si ça bloque</summary>

La première fois, compte quelques minutes.

</details>

## 2. Ouvrir deux terminaux

1. Le serveur, où tu es administrateur :
   ```
   ./labo ad terminal
   ```
2. Le poste d’un salarié, dans un second terminal :
   ```
   ./labo ad poste
   ```

**Tu dois obtenir :** L’invite montre `dc1` dans le premier, et `poste-01` dans le second.

<details><summary>Bon à savoir, ou si ça bloque</summary>

`exit` te ramène au terminal du Codespace. Les commandes `./labo` se lancent de là.

</details>

## 3. Apprendre cinq mots

1. **Domaine** : l’entreprise, ici `entreprise.test`.
2. **Contrôleur de domaine** : le serveur qui vérifie les mots de passe, ici `dc1`.
3. **OU**, unité d’organisation : un rangement. On y pose des règles et des délégations.
4. **Groupe** : une liste de personnes. C’est lui qui donne des droits.
5. **sAMAccountName** : le nom court avec lequel on se connecte, comme `awa`.

**Tu dois obtenir :** Tu sais dire la différence entre une OU et un groupe : on range dans l’OU, on donne des droits au groupe.

## Explique-le avec tes mots

<details><summary>Active Directory et Entra ID, est-ce la même chose ?</summary>

Non. Active Directory vit sur les serveurs de l’entreprise et parle LDAP et Kerberos. Entra ID vit dans le cloud de Microsoft et parle OIDC et SAML. Beaucoup d’entreprises ont les deux, reliés par une synchronisation.

</details>

[Tous les labs](README.md) · [Lab suivant](01-ranger-et-creer-les-personnes.md)
