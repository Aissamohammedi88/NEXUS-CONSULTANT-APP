( set -e
export NVM_DIR="$HOME/.nvm"; [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh" >/dev/null 2>&1
P=$(find ~/nexus-consultant-app -maxdepth 4 -name package.json -not -path '*/node_modules/*' -not -path '*/vendor/*' -printf '%d\t%p\n' | sort -n | head -1 | cut -f2-)
cd "$(dirname "$P")"; echo "== $PWD"
cat > /tmp/index.cjs <<'EOF'
// Remplace z-ai-web-dev-sdk : appelle Pollinations UNE requête à la fois (file d'attente globale)
const TXT = process.env.POLLINATIONS_URL || 'https://text.pollinations.ai/openai';
const KEY = () => process.env.POLLINATIONS_KEY || process.env.POLLINATIONS_API_KEY || '';
const GAP = () => Number(process.env.POLLINATIONS_GAP_MS || (KEY() ? 3000 : 16000));
const wait = ms => new Promise(r => setTimeout(r, ms));
const texte = c => typeof c === 'string' ? c : Array.isArray(c) ? c.map(x => x.text || '').join('\n') : JSON.stringify(c);
const G = globalThis.__pollQ || (globalThis.__pollQ = { chain: Promise.resolve(), last: 0 });
function enFile(fn) {
  const run = G.chain.then(async () => {
    const reste = G.last + GAP() - Date.now(); if (reste > 0) await wait(reste);
    try { return await fn(); } finally { G.last = Date.now(); }
  });
  G.chain = run.catch(() => {});
  return run;
}
async function uneRequete(body) {
  const h = { 'Content-Type': 'application/json' }; if (KEY()) h.Authorization = 'Bearer ' + KEY();
  const r = await fetch(TXT, { method: 'POST', headers: h, body: JSON.stringify(body), signal: AbortSignal.timeout(90000) });
  const t = await r.text();
  if (!r.ok) { const e = new Error('Pollinations ' + r.status + ' : ' + t.slice(0, 200)); e.retry = r.status === 429 || r.status >= 500; throw e; }
  let j; try { j = JSON.parse(t); } catch { j = { choices: [{ index: 0, message: { role: 'assistant', content: t } }] }; }
  const m = j?.choices?.[0]?.message || {};
  const c = (typeof m.content === 'string' && m.content.trim()) ? m.content : (m.reasoning_content || '');
  if (!c.trim()) { const e = new Error('Pollinations : réponse vide'); e.retry = true; throw e; }
  m.content = c; return j;
}
async function appel(body) {
  let derniere;
  for (let i = 0; i < 5; i++) {
    try { return await enFile(() => uneRequete(body)); }
    catch (e) {
      derniere = e; console.error('[pollinations] essai ' + (i + 1) + ' : ' + e.message);
      if (e.retry === false) throw e;
      await wait(4000 * (i + 1));
    }
  }
  throw derniere;
}
class ZAI {
  static async create() { return new ZAI(); }
  constructor() {
    this.chat = { completions: { create: async (p = {}) => {
      const body = { model: process.env.POLLINATIONS_MODEL || 'openai', private: true, referrer: 'nexus-consultant-app',
        messages: (p.messages || []).map(m => ({ role: ['system', 'assistant'].includes(m.role) ? m.role : 'user', content: texte(m.content) })) };
      if (p.temperature != null) body.temperature = p.temperature;
      return appel(body);
    } } };
    this.images = { generations: { create: async (p = {}) => {
      const [w, hh] = String(p.size || '1024x1024').split('x');
      const u = 'https://image.pollinations.ai/prompt/' + encodeURIComponent(p.prompt || '') + '?width=' + w + '&height=' + hh + '&nologo=true';
      const r = await enFile(() => fetch(u)); if (!r.ok) throw new Error('Pollinations image ' + r.status);
      return { created: Date.now(), data: [{ base64: Buffer.from(await r.arrayBuffer()).toString('base64') }] };
    } } };
  }
}
module.exports = ZAI; module.exports.default = ZAI; module.exports.ZAI = ZAI;
EOF
node --check /tmp/index.cjs
for d in vendor/z-ai-pollinations node_modules/z-ai-web-dev-sdk; do [ -d "$d" ] && cp /tmp/index.cjs "$d/index.cjs" && echo "OK $d"; done
rm -rf .next
for p in $(ss -ltnpH "sport = :3001" | grep -oP 'pid=\K[0-9]+' | sort -u); do kill "$p" 2>/dev/null; done; sleep 2
echo "=== Relance (Ctrl+C pour arrêter) ==="
npm run dev -- -p 3001 2>/dev/null || npm run dev )
