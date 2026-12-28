#!/bin/bash
# Lab 8 : un AD qui a vécu. Tout est fictif.
S=/var/lib/samba/private/sam.ldb; D=DC=entreprise,DC=test; O="OU=Entreprise"; P="OU=Personnes,$O"
bash /ad/outils/base.sh >/dev/null 2>&1
samba-tool domain passwordsettings set --min-pwd-length=7 --account-lockout-threshold=0 >/dev/null
samba-tool user create paul Paul-Labo-2022 --userou="$P" --given-name=Paul --surname=Exemple --department=Compta >/dev/null
samba-tool user create stagiaire Stage-Labo-2023 --userou="$P" --given-name=Stage --surname=Exemple --department=RH >/dev/null
samba-tool user create svc-fax Fax-Labo-2016 --userou="OU=Services,$O" --description="Fax, ne pas toucher. mdp : Fax-Labo-2016" >/dev/null
modifie() { printf 'dn: %s\nchangetype: modify\n%s\n' "$1" "$2" | ldbmodify -H $S --relax >/dev/null; }
modifie "CN=Paul Exemple,$P,$D" $'replace: lastLogonTimestamp\nlastLogonTimestamp: 133100000000000000'
modifie "CN=Stage Exemple,$P,$D" $'replace: lastLogonTimestamp\nlastLogonTimestamp: 133350000000000000'
modifie "CN=Stage Exemple,$P,$D" $'replace: userAccountControl\nuserAccountControl: 544'
for u in awa karim salma ines nadia victor hugo adm-victor svc-fax; do m=Bienvenue-2027; [ $u = adm-victor ] && m=Admin-Victor-2027; [ $u = svc-fax ] && m=Fax-Labo-2016; echo $m | kinit -c /tmp/abime $u >/dev/null 2>&1; done; rm -f /tmp/abime
samba-tool group add Imprimantes --groupou="OU=Groupes,$O" >/dev/null; samba-tool group addmembers Imprimantes hugo,svc-fax >/dev/null; samba-tool group addmembers "Domain Admins" Imprimantes >/dev/null
SID=$(chercher '(sAMAccountName=Domain Users)' objectSid | sed -n 's/^objectSid: //p')
samba-tool dsacl set --objectdn="$P,$D" --sddl="(OA;CIIO;CR;00299570-246d-11d0-a768-00aa006e0529;bf967aba-0de6-11d0-a285-00aa003049e2;$SID)" >/dev/null
echo "Le vieux domaine est en place. À toi de jouer."
