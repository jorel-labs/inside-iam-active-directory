#!/bin/bash
# Contrôleur de domaine du labo. Le domaine est créé au premier démarrage, et remis à neuf par ./labo ad neuf.
set -e
V=/var/lib/samba; D=${DEPOT:-/ad}
cp $D/outils/krb5.conf /etc/krb5.conf
if [ ! -f $V/pret ]; then
  rm -rf $V/* /etc/samba/smb.conf; mkdir -p $V/private $V/partages
  samba-tool domain provision --realm=ENTREPRISE.TEST --domain=ENTREPRISE --server-role=dc --dns-backend=SAMBA_INTERNAL \
    --adminpass='Admin-Labo-2027' --host-name=dc1 --option="posix:eadb=$V/private/eadb.tdb" >/tmp/creation.log 2>&1 || { tail -5 /tmp/creation.log; exit 1; }
  # Un certificat au nom du serveur, signé par une petite autorité du labo
  T=$V/private/tls; mkdir -p $T; cd $T
  openssl req -x509 -newkey rsa:2048 -nodes -days 365 -subj "/CN=Autorite du labo AD" -keyout ca.cle -out ca.pem 2>/dev/null
  openssl req -newkey rsa:2048 -nodes -subj "/CN=dc1.entreprise.test" -addext "subjectAltName=DNS:dc1.entreprise.test" -keyout dc1.cle -out dc1.csr 2>/dev/null
  openssl x509 -req -in dc1.csr -CA ca.pem -CAkey ca.cle -days 365 -copy_extensions copy -out dc1.pem 2>/dev/null; chmod 600 *.cle
  cat > /etc/samba/smb.conf <<C
[global]
    netbios name = DC1
    realm = ENTREPRISE.TEST
    workgroup = ENTREPRISE
    server role = active directory domain controller
    server services = s3fs, rpc, wrepl, ldap, cldap, kdc, drepl, winbindd, ntp_signd, kcc
    posix:eadb = $V/private/eadb.tdb
    tls certfile = $T/dc1.pem
    tls keyfile = $T/dc1.cle
    tls cafile = $T/ca.pem
    ldap server require strong auth = yes
    winbind use default domain = yes
    log level = 1

[sysvol]
    path = $V/sysvol
    read only = No
[netlogon]
    path = $V/sysvol/entreprise.test/scripts
    read only = No
[dossiers]
    path = $V/partages
    read only = No
C
  cp /etc/samba/smb.conf $V/smb.conf; mkdir -p "$V/partages/Compta" "$V/partages/Paie"; echo "Budget 2027 : 120 000 euros (fictif)" > $V/partages/Compta/budget.txt; echo "Fiches de paie fictives" > $V/partages/Paie/janvier.txt; chmod -R 777 $V/partages
  # Au départ : une seule boîte, tout le monde au même endroit
  touch $V/pret
fi
cp $V/smb.conf /etc/samba/smb.conf
mkdir -p $D/confiance && cp $V/private/tls/ca.pem $D/confiance/ad-labo.pem && chmod 644 $D/confiance/ad-labo.pem
exec samba --foreground --no-process-group --debug-stdout
