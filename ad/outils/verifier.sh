#!/bin/bash
# Vérifications des labs AD, lancées sur le contrôleur : ./labo ad 1 à 8
D=DC=entreprise,DC=test; O=OU=Entreprise,$D; DC=dc1.entreprise.test; B=Bienvenue-2027; rate=0; export KRB5CCNAME=/tmp/verif-ad
p() { if ( eval "$2" ) >/dev/null 2>&1; then echo "  [x] $1"; else echo "  [ ] $1"; [ -n "$3" ] && echo "        Piste : $3"; rate=$((rate+1)); fi; }
v() { chercher "$1" "${@:2}"; }
a() { v "$1" "$2" | sed -n "s/^$2: //p"; }
la() { v "(sAMAccountName=$1)" | grep -qi "^sAMAccountName: $1$"; }
dans() { v "(&(sAMAccountName=$1)(memberOf:1.2.840.113556.1.4.1941:=$2))" | grep -q sAMAccountName; }
direct() { v "(&(sAMAccountName=$1)(memberOf=$2))" | grep -q sAMAccountName; }
actif() { la "$1" && ! v "(&(sAMAccountName=$1)(userAccountControl:1.2.840.113556.1.4.803:=2))" | grep -q sAM; }
entre() { echo "$2" | timeout 15 kinit -c /tmp/verif-ad "$1" 2>&1; }
fichier() { timeout 20 smbclient //$DC/dossiers -U "$1%$2" -c "$3" 2>&1; }
DA="CN=Domain Admins,CN=Users,$D"; AD="CN=Administrators,CN=Builtin,$D"
jetable() { samba-tool user delete essai-labo; samba-tool user create essai-labo Jetable-Labo-2027 --userou="OU=Personnes,OU=Entreprise"; } >/dev/null 2>&1
jette() { samba-tool user delete essai-labo >/dev/null 2>&1; rm -f /tmp/verif-ad; }
case "$1" in
1)
  p "Les quatre rangements existent" "for i in Personnes Groupes Services Administrateurs; do v \"(distinguishedName=OU=\$i,$O)\" ou | grep -q '^ou' || exit 1; done" "samba-tool ou create"
  p "Awa est dans Personnes" "a '(sAMAccountName=awa)' distinguishedName | grep -q 'OU=Personnes,OU=Entreprise'" "--userou='OU=Personnes,OU=Entreprise'"
  p "Elle travaille à la Compta" "[ \"\$(a '(sAMAccountName=awa)' department)\" = Compta ]" "--department=Compta"
  p "Awa peut ouvrir une session" "entre awa $B | grep -qv xx && klist /tmp/verif-ad" "mot de passe Bienvenue-2027"
  p "Les sept personnes sont là" "[ \$(v '(&(objectCategory=person)(department=*))' | grep -c '^sAM') -ge 7 ]" "la boucle qui lit personnes.csv"
  p "Personne n'est resté dans le rangement par défaut" "! v '(&(objectCategory=person)(department=*))' distinguishedName | grep -q 'CN=Users'" ;;
2)
  p "GG_Compta réunit Awa, Salma et Victor" "direct awa 'CN=GG_Compta,OU=Groupes,$O' && direct salma 'CN=GG_Compta,OU=Groupes,$O' && direct victor 'CN=GG_Compta,OU=Groupes,$O'"
  p "DL_Compta_Ecriture est un groupe de domaine local" "[ \"\$(a '(sAMAccountName=DL_Compta_Ecriture)' groupType)\" = -2147483644 ]" "--group-scope=Domain"
  p "Il contient le groupe, pas les personnes" "direct GG_Compta 'CN=DL_Compta_Ecriture,OU=Groupes,$O' && ! direct awa 'CN=DL_Compta_Ecriture,OU=Groupes,$O'"
  p "Awa écrit dans le dossier Compta" "fichier awa $B 'cd Compta; put /etc/hostname verif.txt; del verif.txt' | grep -q putting && ! fichier awa $B 'cd Compta; ls' | grep -q DENIED" "droits du dossier : smbcacls, avec CHANGE pour DL_Compta_Ecriture"
  jetable; p "Quelqu'un d'un autre service n'y entre pas" "fichier essai-labo Jetable-Labo-2027 'cd Compta; ls' | grep -q DENIED" "retire Everyone des droits du dossier"; jette ;;
3)
  jetable
  p "GG_Support existe, avec Nadia dedans" "direct nadia 'CN=GG_Support,OU=Groupes,$O'"
  p "Nadia peut remettre un mot de passe dans Personnes" "timeout 30 samba-tool user setpassword essai-labo --newpassword=Remis-Par-Nadia-27 -H ldap://$DC -U nadia%$B" "la règle de délégation porte sur OU=Personnes, pour GG_Support"
  p "Elle ne peut pas toucher aux administrateurs" "la adm-victor && ! timeout 30 samba-tool user setpassword adm-victor --newpassword=Remis-Par-Nadia-27 -H ldap://$DC -U nadia%$B" "adm-victor dans OU=Administrateurs"
  p "Elle ne peut pas désactiver quelqu'un" "! timeout 30 samba-tool user disable essai-labo -H ldap://$DC -U nadia%$B"
  p "Nadia n'est administratrice de rien" "! dans nadia '$DA' && ! dans nadia '$AD'"
  jette ;;
4)
  p "Le nom de l'intranet est rattaché à svc-intranet" "a '(sAMAccountName=svc-intranet)' servicePrincipalName | grep -qi '^HTTP/intranet.entreprise.test$'" "samba-tool spn add HTTP/intranet.entreprise.test svc-intranet"
  p "Un seul compte porte ce nom" "[ \$(v '(servicePrincipalName=HTTP/intranet.entreprise.test)' | grep -c '^sAM') = 1 ]"
  p "Awa obtient un ticket pour l'intranet" "entre awa $B; kvno -c /tmp/verif-ad HTTP/intranet.entreprise.test"; jette ;;
5)
  M=$(samba-tool domain passwordsettings show)
  p "Douze caractères au moins" "[ \$(echo \"$M\" | sed -n 's/^Minimum password length: //p') -ge 12 ]" "samba-tool domain passwordsettings set --min-pwd-length=12"
  p "Cinq erreurs bloquent le compte" "[ \"\$(echo \"$M\" | sed -n 's/^Account lockout threshold (attempts): //p')\" = 5 ]"
  jetable; for i in 1 2 3 4 5 6; do entre essai-labo faux >/dev/null; done
  p "Le blocage marche vraiment" "entre essai-labo Jetable-Labo-2027 | grep -qi revoked"; jette
  R=$(samba-tool domain passwordsettings pso show-user adm-victor 2>&1)
  p "Les administrateurs ont une règle plus stricte" "echo \"$R\" | grep -q 'PSO_Admins' && [ \$(echo \"$R\" | sed -n 's/^Minimum password length: //p') -ge 16 ]" "samba-tool domain passwordsettings pso create PSO_Admins, puis pso apply"
  p "Hugo est débloqué" "entre hugo $B | grep -qvi revoked; klist /tmp/verif-ad" "samba-tool user unlock hugo"; rm -f /tmp/verif-ad ;;
6)
  p "Les comptes de service sont là" "la svc-copie && la svc-scan && la svc-intranet" "./labo ad services, et le lab 4"
  p "Aucun n'est administrateur du domaine" "la svc-copie && ! dans svc-copie '$DA' && ! dans svc-scan '$DA' && ! dans svc-intranet '$DA'" "samba-tool group removemembers"
  p "Leurs vieux mots de passe ne marchent plus" "la svc-copie && entre svc-copie Copie-2019 | grep -qi 'incorrect\|failed' && entre svc-scan Scan-2018 | grep -qi 'incorrect\|failed'" "samba-tool user setpassword, avec 25 caractères au moins"
  chiffre() { rm -f /tmp/verif-ad; entre awa $B >/dev/null; kvno -c /tmp/verif-ad "$1" >/dev/null 2>&1 && klist -e /tmp/verif-ad | grep -A1 "$1" | grep -q 'tkt): aes256.*aes256'; }
  p "Leurs tickets sont en AES, plus en RC4" "chiffre BACKUP/copie.entreprise.test && chiffre SCAN/scan.entreprise.test && chiffre HTTP/intranet.entreprise.test" "msDS-SupportedEncryptionTypes: 24, puis un nouveau mot de passe"
  p "Chacun a un responsable écrit" "for i in svc-copie svc-scan svc-intranet; do a \"(sAMAccountName=\$i)\" description | grep -qi responsable || exit 1; done" "champ description"; rm -f /tmp/verif-ad ;;
8)
  p "Le vieux domaine est en place" "la svc-fax && la Imprimantes" "./labo ad abimer"
  p "Les comptes dormants sont désactivés, pas supprimés" "la paul && ! actif paul && la stagiaire && ! actif stagiaire" "cherche les lastLogonTimestamp anciens"
  p "Plus aucun compte n'accepte un mot de passe vide" "! v '(&(objectCategory=person)(userAccountControl:1.2.840.113556.1.4.803:=32)(!(sAMAccountName=Guest)))' | grep -q sAM" "le drapeau 32 de userAccountControl"
  p "Seuls Administrator et adm-victor administrent le domaine" "[ \"\$(v '(&(objectCategory=person)(memberOf:1.2.840.113556.1.4.1941:=$DA))' | sed -n 's/^sAMAccountName: //p' | sort | xargs)\" = 'Administrator adm-victor' ]" "regarde les groupes dans les groupes"
  p "Aucun mot de passe n'est écrit dans une description" "! v '(description=*)' description | grep -qi 'mdp\|mot de passe'"
  p "Le mot de passe du fax a changé" "la svc-fax && entre svc-fax Fax-Labo-2016 | grep -qi 'incorrect\|failed\|revoked'"
  p "N'importe qui ne peut plus remettre un mot de passe" "samba-tool dsacl get --objectdn='OU=Personnes,$O' | tail -1 | grep -q . && ! samba-tool dsacl get --objectdn='OU=Personnes,$O' | tr '(' '\n' | grep 00299570-246d-11d0-a768-00aa006e0529 | grep -qE -- '-513\)|;DU\)|;WD\)|;AU\)'" "samba-tool dsacl get, puis dsacl delete"
  p "La politique de mots de passe est revenue" "M=\$(samba-tool domain passwordsettings show); [ \$(echo \"\$M\" | sed -n 's/^Minimum password length: //p') -ge 12 ] && echo \"\$M\" | grep -q 'threshold (attempts): [1-9]'" "lab 5"
  p "Les autres peuvent toujours travailler" "entre awa $B; klist /tmp/verif-ad"; rm -f /tmp/verif-ad ;;
*) echo "Choisis un lab : 1 à 8"; exit 1 ;;
esac
if [ $rate = 0 ]; then echo "RÉUSSI : lab $1 terminé."; else echo "PAS ENCORE : $rate point(s) à revoir."; exit 1; fi
