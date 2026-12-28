# Active Directory

![Huit serveurs. Chaque lab terminé en rallume un.](images/piece.webp)

8 labs guidés sur l’annuaire de la plupart des entreprises : personnes, groupes, partages, délégation, Kerberos, comptes de service, liaison avec Keycloak, puis le nettoyage d’un vieux domaine.

[![Ouvrir dans GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/jorel-labs/inside-iam-active-directory)

**[Suivre les labs sur le site](https://jorel-labs.github.io/inside-iam/ad/)**, avec les cases à cocher, le chronomètre et l’attestation.

## Démarrer

1. Clique sur le bouton **Open in GitHub Codespaces**, puis attends que le terminal soit prêt.
2. Lance la commande ci-dessous. Compte quelques minutes.
3. Ouvre le premier lab.

```bash
./labo ad demarrer
```

## Ce que tu vas faire marcher

1. **Awa** ouvre sa session.
2. **Le contrôleur** vérifie son mot de passe.
3. **Le ticket** prouve son identité pendant quelques heures.
4. **Le groupe** donne le droit.
5. **Le partage** s’ouvre sans autre mot de passe.

## Tes accès

| Où | Identifiant ou commande | Mot de passe |
|---|---|---|
| Serveur dc1 | `./labo ad terminal` |  |
| Poste d’un salarié | `./labo ad poste` |  |

Tout est fictif : les personnes, l’entreprise et les mots de passe.

## Les 8 labs

| | Lab | Durée | Ce que tu y fais |
|---|---|---|---|
| 0 | [Ouvrir le domaine](labs/00-ouvrir-le-domaine.md) | 10 min | Démarrer un domaine Active Directory rien qu’à toi, et comprendre les mots de base. |
| 1 | [Ranger et créer les personnes](labs/01-ranger-et-creer-les-personnes.md) | 30 min | Le domaine est vide. Tu crées les rangements, puis sept personnes. |
| 2 | [Donner accès à un dossier](labs/02-donner-acces-a-un-dossier.md) | 35 min | La compta doit écrire dans son dossier partagé. Les autres ne doivent même pas l’ouvrir. |
| 3 | [Déléguer au support](labs/03-deleguer-au-support.md) | 30 min | Nadia, au support, doit remettre des mots de passe. Elle ne doit pas devenir administratrice pour autant. |
| 4 | [Comprendre Kerberos](labs/04-comprendre-kerberos.md) | 40 min | Awa se connecte le matin, puis tout s’ouvre sans mot de passe. Tu regardes comment, puis tu répares deux pannes classiques. |
| 5 | [Mots de passe et comptes bloqués](labs/05-mots-de-passe-et-comptes-bloques.md) | 30 min | Fixer une règle pour tous, une plus stricte pour les administrateurs, et traiter le ticket le plus fréquent du support. |
| 6 | [Remettre de l’ordre dans les comptes de service](labs/06-remettre-de-l-ordre-dans-les-comptes-de-service.md) | 40 min | Des robots tournent avec de vieux comptes, parfois administrateurs. Tu fais l’inventaire et tu réduis le risque. |
| 7 | [Relier le domaine à Keycloak](labs/07-relier-le-domaine-a-keycloak.md) | 40 min | Les salariés ouvrent les applis web avec leur mot de passe Windows. Keycloak lit AD, sans jamais le modifier. |
| 8 | [Défi : le vieux domaine](labs/08-defi-le-vieux-domaine.md) | 1 h 15 | Tu arrives dans une entreprise. L’AD a quinze ans, l’ancien administrateur est parti, et un audit commence lundi. |

Fais-les dans l’ordre : chacun utilise ce que tu as construit avant. Une commande vérifie ton travail à la fin de chaque lab.

## À la fin, tu sauras

- Construire un domaine, des groupes et des partages
- Déléguer au support sans tout donner
- Dépanner Kerberos
- Nettoyer les comptes de service

## Arrêter et recommencer

- `./labo arreter` éteint le labo. Arrête aussi le Codespace pour garder ton quota.
- `./labo reparer` relance ce qui bloque.
- `./labo zero` remet tout à neuf et efface tes réglages.

Les autres parcours : https://jorel-labs.github.io/inside-iam/

© Jorel. Licence [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/deed.fr) : partage avec le lien, sans vendre ni publier une version modifiée.
