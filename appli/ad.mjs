// Lab AD 7 : le domaine Keycloak « bureau », relié à l'annuaire du labo AD. ./labo ad relier | 7
const E = process.env, KC = E.URL_KEYCLOAK_INTERNE || E.URL_KEYCLOAK || 'http://localhost:8080', PUB = E.URL_KEYCLOAK || 'http://localhost:8080', R = 'bureau';
let jeton;
async function kc(chemin, methode = 'GET', corps) {
  jeton ??= (await (await fetch(`${KC}/realms/master/protocol/openid-connect/token`, { method: 'POST', body: new URLSearchParams({ grant_type: 'password', client_id: 'admin-cli', username: E.ADMIN_KEYCLOAK || 'admin', password: E.ADMIN_KEYCLOAK_MDP || 'admin-labo' }) })).json()).access_token;
  const r = await fetch(`${KC}/admin/realms${chemin}`, { method: methode, headers: { authorization: `Bearer ${jeton}`, 'content-type': 'application/json' }, body: corps && JSON.stringify(corps) }), t = await r.text();
  if (!r.ok && r.status !== 404) throw new Error(`Keycloak ${methode} ${chemin} : ${r.status} ${t.slice(0, 200)}`);
  return r.status === 404 ? null : t ? JSON.parse(t) : null;
}
const entre = async (nom, mdp) => { const r = await fetch(`${KC}/realms/${R}/protocol/openid-connect/token`, { method: 'POST', body: new URLSearchParams({ grant_type: 'password', client_id: 'essai', username: nom, password: mdp, scope: 'openid' }) }); return r.ok ? JSON.parse(Buffer.from((await r.json()).access_token.split('.')[1], 'base64url')) : null; };
export async function prepareAd() {
  if (!(await kc(`/${R}`))) await kc('', 'POST', { realm: R, displayName: 'Bureau', enabled: true, sslRequired: 'none', eventsEnabled: true, clients: [{ clientId: 'essai', name: 'Essai de connexion', publicClient: true, directAccessGrantsEnabled: true, standardFlowEnabled: false, protocolMappers: [{ name: 'groupes', protocol: 'openid-connect', protocolMapper: 'oidc-group-membership-mapper', config: { 'claim.name': 'groupes', 'full.path': 'false', 'access.token.claim': 'true' } }] }] });
  console.log(`Domaine « bureau » prêt, et Keycloak connaît l'autorité du labo AD.\n  Console : ${PUB}/admin/master/console/#/${R}   (admin / admin-labo)`);
}
export async function connecteAd(nom, mdp) {
  if (!nom || !mdp) return console.log('Écris par exemple : ./labo ad connecter awa Bienvenue-2027');
  const c = await entre(nom, mdp); console.log(c ? `Connexion acceptée : ${c.preferred_username}, ${c.name || 'sans nom'}, groupes : ${(c.groupes || []).join(', ') || 'aucun'}` : 'Connexion refusée. Regarde Events, User events dans la console.');
}
export const verifsAd = {
  async 7() {
    const f = (await kc(`/${R}/components?type=org.keycloak.storage.UserStorageProvider`))?.find((x) => x.providerId === 'ldap'), c = (k) => f?.config?.[k]?.[0] || '';
    const m = f ? await kc(`/${R}/components?parent=${f.id}`) : [], a = f ? await entre('awa', 'Bienvenue-2027') : null;
    return [
      ['Le domaine « bureau » existe', !!(await kc(`/${R}`)), './labo ad relier'],
      ['Keycloak est relié à un annuaire de type Active Directory', c('vendor') === 'ad', 'User federation, Add LDAP providers, Vendor : Active Directory'],
      ['La liaison est chiffrée', /^ldaps:\/\/dc1\.entreprise\.test/.test(c('connectionUrl')), 'ldaps://dc1.entreprise.test:636, avec le nom exact du certificat'],
      ['Keycloak ne fait que lire', c('editMode') === 'READ_ONLY', 'Edit mode : READ_ONLY'],
      ['Il utilise son propre compte, pas celui de l’administrateur', /svc-keycloak/i.test(c('bindDn')), 'Bind DN : svc-keycloak@entreprise.test'],
      ['Il ne voit que les personnes de l’entreprise', /^OU=Personnes,OU=Entreprise,DC=entreprise,DC=test$/i.test(c('usersDn').replace(/\s*,\s*/g, ',')), 'Users DN : OU=Personnes,OU=Entreprise,DC=entreprise,DC=test'],
      ['Awa se connecte avec son mot de passe Windows', !!a, './labo ad connecter awa Bienvenue-2027'],
      ['Ses groupes arrivent dans le jeton', m.some((x) => x.providerId === 'group-ldap-mapper') && !!a?.groupes?.includes('GG_Compta'), 'onglet Mappers, group-ldap-mapper'],
    ];
  },
};
