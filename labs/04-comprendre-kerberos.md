# Lab 4 : Comprendre Kerberos

<img src="../images/lab-4.webp" width="180" alt="">

Awa se connecte le matin, puis tout s’ouvre sans mot de passe. Tu regardes comment, puis tu répares deux pannes classiques.

[Faire ce lab sur le site, avec les cases à cocher](https://jorel-labs.github.io/inside-iam-active-directory/lab-4/)

Durée : 40 min. Avant : Lab 3

## 1. Prendre un ticket

1. Sur le poste, mot de passe `Bienvenue-2027` :
   ```
   kinit awa
   ```
2. Lance :
   ```
   klist
   ```

**Tu dois obtenir :** Un ticket **krbtgt**, valable dix heures.

<details><summary>Bon à savoir, ou si ça bloque</summary>

C’est comme le bracelet d’un festival. On montre son identité une fois à l’entrée. Ensuite, le bracelet suffit.

</details>

## 2. Ouvrir le dossier sans mot de passe

1. Lance :
   ```
   smbclient //dc1.entreprise.test/dossiers --use-krb5-ccache=/tmp/tickets -c "cd Compta; ls"
   ```
2. Lance :
   ```
   klist
   ```

**Tu dois obtenir :** Un second ticket est apparu : **cifs/dc1.entreprise.test**. Un ticket par service.

## 3. Panne 1 : l’horloge

1. Le poste avance de vingt minutes :
   ```
   faketime "+20 minutes" kinit awa
   ```

**Tu dois obtenir :** « Clock skew too great ».

<details><summary>Bon à savoir, ou si ça bloque</summary>

Kerberos refuse un écart de plus de cinq minutes, pour qu’un vieux ticket ne puisse pas resservir. Face à un poste qui n’accepte plus aucun mot de passe, regarde l’heure avant de le remettre à zéro.

</details>

## 4. Panne 2 : le service inconnu

1. L’intranet tourne avec un compte de service. Sur le serveur :
   ```
   samba-tool user create svc-intranet Intranet-Labo-2019 --userou="OU=Services,OU=Entreprise"
   ```
2. Sur le poste, demande un ticket pour l’intranet :
   ```
   kvno HTTP/intranet.entreprise.test
   ```

**Tu dois obtenir :** « Server not found in Kerberos database ».

<details><summary>Bon à savoir, ou si ça bloque</summary>

Le nom d’un service s’appelle un SPN. Ici, personne ne l’a déclaré. L’utilisateur, lui, voit une fenêtre qui redemande son mot de passe sans fin.

</details>

## 5. Réparer

1. Sur le serveur :
   ```
   samba-tool spn add HTTP/intranet.entreprise.test svc-intranet
   ```
2. Sur le poste, relance `kvno`.

**Tu dois obtenir :** « kvno = 2 », ou un autre nombre : le ticket est là.

## Vérifie ton travail

```bash
./labo ad 4
```

## La même chose sur un vrai Windows

`klist` existe aussi sous Windows. Pour les noms : `setspn -S HTTP/intranet.entreprise.test svc-intranet`. Et `setspn -X` trouve les noms déclarés deux fois, l’autre grande cause de panne.

## Explique-le avec tes mots

<details><summary>On ouvre le partage par son adresse IP et le SSO ne marche plus. Pourquoi ?</summary>

Le ticket est fait pour un nom. Avec une adresse IP, aucun nom ne correspond, et Windows retombe sur NTLM, plus ancien et moins sûr.

</details>

<details><summary>Que contient le ticket ?</summary>

Le nom d’Awa, ses groupes et une heure de fin, chiffrés avec la clé du service. Le service le lit sans rappeler le contrôleur de domaine.

</details>

[Tous les labs](README.md) · [Lab suivant](05-mots-de-passe-et-comptes-bloques.md)
