#!/usr/bin/env bash
# brancher_ia_gratuite.sh — nexus-consultant-app : IA 100 % gratuite, SANS AUCUNE CLÉ
# Remplace vendor/z-ai-pollinations/index.cjs (même interface ZAI : routes inchangées).
# Chat : Pollinations -> flm -> JarvisClaw -> Vireonix -> apiaifree -> GrexLabs -> BlockRun ; image : Pollinations.
# Usage : bash brancher_ia_gratuite.sh [--sans-lancer]
set -uo pipefail
LANCER=1; [ "${1:-}" = "--sans-lancer" ] && LANCER=0
export NVM_DIR="$HOME/.nvm"; [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh" >/dev/null 2>&1
RACINE="${NEXUS_APP:-$HOME/nexus-consultant-app}"

echo "== [1/5] Localisation du vrai projet =="
P=$(find "$RACINE" -maxdepth 4 -name package.json -not -path '*/node_modules/*' -not -path '*/vendor/*' -printf '%d\t%p\n' 2>/dev/null | sort -n | head -1 | cut -f2-)
[ -z "$P" ] && { echo "Aucun package.json sous $RACINE"; exit 1; }
APP="$(dirname "$P")"; cd "$APP"; echo "  projet : $APP"
V="vendor/z-ai-pollinations/index.cjs"
[ -f "$V" ] || { echo "  $V absent : arrêt (rien modifié)"; exit 1; }
echo "  routes qui utilisent z-ai-web-dev-sdk :"; grep -rln "z-ai-web-dev-sdk" app --include=*.ts --include=*.tsx 2>/dev/null | sed 's/^/    /'

echo "== [2/5] Sauvegarde =="
[ -f "$V.avant-gratuit" ] || cp "$V" "$V.avant-gratuit"; echo "  $V.avant-gratuit"

echo "== [3/5] Écriture du nouveau pont (aucune clé demandée) =="
cat > /tmp/index.cjs <<'EOF'
// z-ai-pollinations (multi, sans clé) — remplace z-ai-web-dev-sdk, même interface ZAI
// Chat : Pollinations -> flm -> JarvisClaw -> Vireonix -> apiaifree -> GrexLabs -> BlockRun  (tous gratuits, sans clé)
//        + facultatif si présents dans l'environnement : POLLINATIONS_KEY, GROQ_API_KEY, OPENROUTER_API_KEY, OLLAMA_MODEL
// Image : Pollinations (gratuit, sans clé)
const E = process.env;
const wait = ms => new Promise(r => setTimeout(r, ms));
const texte = c => typeof c === 'string' ? c : Array.isArray(c) ? c.map(x => x.text || '').join('\n') : JSON.stringify(c);
const G = globalThis.__iaMulti || (globalThis.__iaMulti = { dernier: {}, panne: {} });
const PANNE_MS = Number(E.IA_PANNE_MS || 600000);          // fournisseur en erreur : écarté 10 min

function fournisseurs() {
  const l = [];
  if (E.POLLINATIONS_KEY) l.push({ nom: 'pollinations-cle', url: 'https://gen.pollinations.ai/v1/chat/completions', cle: E.POLLINATIONS_KEY, modele: E.POLLINATIONS_MODEL || 'openai' });
  l.push(
    { nom: 'pollinations', url: 'https://text.pollinations.ai/openai', ecart: 46000 },   // 1 réponse / 45 s par réseau
    { nom: 'flm',          url: 'https://flm.stonech.at/v1/chat/completions' },
    { nom: 'jarvisclaw',   url: 'https://api.jarvisclaw.ai/v1/chat/completions', modele: 'auto/free' },
    { nom: 'vireonix',     url: 'https://vireonix.ai/v1/chat/completions', modele: 'auto' },
    { nom: 'apiaifree',    url: 'https://api.apiaifree.com/v1/chat/completions' },
    { nom: 'grexlabs',     url: 'https://www.grexlabs.in/api/v1/chat/completions', modele: 'auto:free' },
    { nom: 'blockrun',     url: 'https://blockrun.ai/api/v1/chat/completions', modele: 'nvidia/nemotron-3.5-lightning' });
  if (E.GROQ_API_KEY) l.push({ nom: 'groq', url: 'https://api.groq.com/openai/v1/chat/completions', cle: E.GROQ_API_KEY, modele: E.GROQ_MODEL || 'llama-3.1-8b-instant' });
  if (E.OPENROUTER_API_KEY) l.push({ nom: 'openrouter', url: 'https://openrouter.ai/api/v1/chat/completions', cle: E.OPENROUTER_API_KEY, modele: E.OPENROUTER_MODEL || 'openrouter/free' });
  if (E.OLLAMA_MODEL) l.push({ nom: 'ollama', url: (E.OLLAMA_URL || 'http://127.0.0.1:11434') + '/v1/chat/completions', modele: E.OLLAMA_MODEL });
  const ordre = (E.IA_ORDRE || '').split(',').map(s => s.trim()).filter(Boolean);   // ex. IA_ORDRE=vireonix,flm
  return ordre.length ? l.filter(f => ordre.includes(f.nom)).sort((a, b) => ordre.indexOf(a.nom) - ordre.indexOf(b.nom)) : l;
}

async function uneRequete(f, base) {
  const body = { ...base }; if (f.modele) body.model = f.modele;
  const h = { 'Content-Type': 'application/json' }; if (f.cle) h.Authorization = 'Bearer ' + f.cle;
  G.dernier[f.nom] = Date.now();
  const r = await fetch(f.url, { method: 'POST', headers: h, body: JSON.stringify(body), signal: AbortSignal.timeout(Number(E.IA_TIMEOUT_MS || 60000)) });
  const t = await r.text();
  if (!r.ok) throw new Error(r.status + ' ' + t.slice(0, 160));
  if (/^Free limit reached/i.test(t)) throw new Error('limite gratuite atteinte');
  let j; try { j = JSON.parse(t); } catch { j = { choices: [{ index: 0, message: { role: 'assistant', content: t } }] }; }
  const m = j?.choices?.[0]?.message || {};
  const c = (typeof m.content === 'string' && m.content.trim()) ? m.content : (m.reasoning_content || '');
  if (!c.trim()) throw new Error('réponse vide');
  m.content = c; j._fournisseur = f.nom; return j;
}

// Essaie chaque fournisseur une fois, dans l'ordre ; saute ceux en panne ou trop récents (limite par IP)
async function appel(base) {
  const erreurs = [];
  for (let tour = 0; tour < 2; tour++) {
    for (const f of fournisseurs()) {
      const now = Date.now();
      if ((G.panne[f.nom] || 0) > now) continue;
      if (f.ecart && now - (G.dernier[f.nom] || 0) < f.ecart) continue;
      try { return await uneRequete(f, base); }
      catch (e) { erreurs.push(f.nom + ' : ' + e.message); console.error('[ia] ' + f.nom + ' : ' + e.message); G.panne[f.nom] = Date.now() + PANNE_MS; }
    }
    if (tour === 0) { G.panne = {}; await wait(3000); }      // tous en panne : on réessaie une fois
  }
  throw new Error('Aucun fournisseur IA gratuit n\'a répondu :\n' + erreurs.join('\n'));
}

class ZAI {
  static async create() { return new ZAI(); }
  constructor() {
    this.chat = { completions: { create: async (p = {}) => {
      const base = { messages: (p.messages || []).map(m => ({ role: ['system', 'assistant'].includes(m.role) ? m.role : 'user', content: texte(m.content) })) };
      if (p.temperature != null) base.temperature = p.temperature;
      return appel(base);
    } } };
    this.images = { generations: { create: async (p = {}) => {
      const [w, hh] = String(p.size || '1024x1024').split('x');
      const u = 'https://image.pollinations.ai/prompt/' + encodeURIComponent(p.prompt || '') + '?width=' + w + '&height=' + hh + '&nologo=true';
      let r;
      for (let i = 0; i < 3; i++) { r = await fetch(u, { signal: AbortSignal.timeout(120000) }); if (r.ok) break; await wait(5000 * (i + 1)); }
      if (!r.ok) throw new Error('Pollinations image ' + r.status);
      return { created: Date.now(), data: [{ base64: Buffer.from(await r.arrayBuffer()).toString('base64') }] };
    } } };
  }
}
module.exports = ZAI; module.exports.default = ZAI; module.exports.ZAI = ZAI; module.exports.fournisseurs = fournisseurs;
EOF
node --check /tmp/index.cjs || { echo "  syntaxe KO : rien remplacé"; exit 1; }
for d in vendor/z-ai-pollinations node_modules/z-ai-web-dev-sdk; do [ -d "$d" ] && cp /tmp/index.cjs "$d/index.cjs" && echo "  installé : $d/index.cjs"; done

echo "== [4/5] Test réel : chaque fournisseur seul, puis la chaîne, puis l'image =="
node -e '
const ZAI=require("./vendor/z-ai-pollinations/index.cjs");
(async()=>{ const z=await ZAI.create(); let ok=0;
 for (const f of ZAI.fournisseurs()) { process.env.IA_ORDRE=f.nom; const t=Date.now();
   try { const j=await z.chat.completions.create({messages:[{role:"user",content:"Réponds uniquement par le mot OK"}]});
         ok++; console.log("  OK    "+f.nom.padEnd(16)+(Date.now()-t+"ms").padStart(7)+"  "+JSON.stringify(j.choices[0].message.content.trim().slice(0,40))); }
   catch(e){ console.log("  ÉCHEC "+f.nom.padEnd(16)+"  "+(e.message.split("\n")[1]||e.message).slice(0,90)); }
   delete globalThis.__iaMulti; }
 delete process.env.IA_ORDRE;
 try { const j=await z.chat.completions.create({messages:[{role:"user",content:"Capitale du Canada en un mot ?"}]}); console.log("  CHAÎNE OK via "+j._fournisseur+" : "+j.choices[0].message.content.trim().slice(0,40)); }
 catch(e){ console.log("  CHAÎNE ÉCHEC"); process.exitCode=1; }
 try { const im=await z.images.generations.create({prompt:"cube bleu",size:"256x256"}); console.log("  IMAGE OK : "+Buffer.from(im.data[0].base64,"base64").length+" octets"); }
 catch(e){ console.log("  IMAGE ÉCHEC : "+e.message); }
 console.log("  "+ok+" fournisseur(s) de chat répondent sur "+ZAI.fournisseurs().length);
})();' 2>/dev/null; T=$?

echo "== [5/5] Relance de l'app =="
echo "  Retour arrière : cp $APP/$V.avant-gratuit $APP/$V && cp $APP/$V $APP/node_modules/z-ai-web-dev-sdk/index.cjs"
[ $LANCER = 0 ] && exit $T
rm -rf .next
for p in $(ss -ltnpH "sport = :3001" 2>/dev/null | grep -oP 'pid=\K[0-9]+' | sort -u); do kill "$p" 2>/dev/null; done; sleep 2
echo "=== http://localhost:3001 (Ctrl+C pour arrêter) ==="
exec npm run dev -- -p 3001
