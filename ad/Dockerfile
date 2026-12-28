# Même image pour le contrôleur de domaine et pour le poste. Samba joue le rôle d'Active Directory.
FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8
RUN apt-get update && apt-get install -y --no-install-recommends samba-ad-dc samba-ad-provision samba-dsdb-modules samba-vfs-modules python3-samba python3-markdown smbclient ldb-tools ldap-utils krb5-user winbind libnss-winbind openssl faketime python3-setproctitle less nano \
 && rm -rf /var/lib/apt/lists/* /etc/samba/smb.conf
