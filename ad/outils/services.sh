#!/bin/bash
# Lab 6 : des comptes de service comme on en trouve partout. Noms et mots de passe fictifs.
S=/var/lib/samba/private/sam.ldb; O="OU=Services,OU=Entreprise"; D=DC=entreprise,DC=test
chercher '(sAMAccountName=svc-copie)' | grep -q svc-copie && { echo "Les comptes de service sont déjà là."; exit 0; }
samba-tool domain passwordsettings set --min-pwd-length=7 >/dev/null
samba-tool user create svc-copie Copie-2019 --userou="$O" --description="Sauvegarde des serveurs" >/dev/null
samba-tool user create svc-scan Scan-2018 --userou="$O" --description="Imprimantes" >/dev/null
samba-tool domain passwordsettings set --min-pwd-length=12 >/dev/null
samba-tool spn add BACKUP/copie.entreprise.test svc-copie >/dev/null; samba-tool spn add SCAN/scan.entreprise.test svc-scan >/dev/null
samba-tool user setexpiry svc-copie --noexpiry >/dev/null; samba-tool user setexpiry svc-scan --noexpiry >/dev/null
samba-tool group addmembers "Domain Admins" svc-copie >/dev/null
echo "Trois lignes dans un vieux tableur : svc-copie, svc-scan, et svc-intranet. Personne ne sait ce qu'ils ont comme droits."
