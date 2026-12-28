#!/bin/bash
# Remplit le domaine comme à la fin du lab 5 : sert au défi, et à qui veut sauter des étapes.
O="OU=Entreprise"
samba-tool ou create "$O"; for i in Personnes Groupes Services Administrateurs; do samba-tool ou create "OU=$i,$O"; done
{ echo 'awa;Awa;Exemple;Compta'; cat /ad/personnes.csv; } | while IFS=';' read -r u p n s; do samba-tool user create "$u" Bienvenue-2027 --given-name="$p" --surname="$n" --department="$s" --mail-address="$u@entreprise.test" --userou="OU=Personnes,$O" </dev/null; done
samba-tool group add GG_Compta --groupou="OU=Groupes,$O"; samba-tool group addmembers GG_Compta awa,salma,victor
samba-tool group add DL_Compta_Ecriture --group-scope=Domain --groupou="OU=Groupes,$O"; samba-tool group addmembers DL_Compta_Ecriture GG_Compta
samba-tool group add GG_Support --groupou="OU=Groupes,$O"; samba-tool group addmembers GG_Support nadia,hugo
samba-tool user create adm-victor Admin-Victor-2027 --userou="OU=Administrateurs,$O"; samba-tool group addmembers "Domain Admins" adm-victor
samba-tool domain passwordsettings set --min-pwd-length=12 --account-lockout-threshold=5 --account-lockout-duration=15 --reset-account-lockout-after=15
