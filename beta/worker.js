// beta file server for the Beta Silver Palace Launcher (Cloudflare Worker + R2 + KV).
// files live in the R2 bucket bound as BETA, codes in the KV namespace bound as CODES:
//   key = sha256(code) in hex, value = JSON {"name": "<who>", "off": false}
// GET /v1/manifest      manifest.json from the bucket
// GET /v1/file/<name>   one file from the bucket (Range works, so curl can resume)
// every request needs "Authorization: Bearer <code>". wrong or switched-off code -> 401.
// codes are only ever stored hashed. beta/codes.sh makes and switches them off.
//
// discord (optional, beta/discord.sh sets it up): POST /discord is the bot's interactions endpoint.
//   /betacode in the server -> if the member has the beta tester role, a new code for them (only they see it);
//   their old code is dropped. KV: "uid:<discord id>" = hash of their current code, value of the hash has "uid".
//   every hour (cron) members who left or lost the role get their code switched off.
//   GET /get/<code> downloads the newest beta app zip in a browser (link the bot hands out).
//   secrets: DISCORD_PUBLIC_KEY, DISCORD_TOKEN, DISCORD_GUILD_ID, DISCORD_ROLE_ID

const NAME = /^[A-Za-z0-9._-]{1,200}$/;

async function sha256hex(text) {
  const d = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(text));
  return [...new Uint8Array(d)].map((b) => b.toString(16).padStart(2, "0")).join("");
}

async function codeOk(code, env) {
  if (!/^[A-Za-z0-9_-]{8,128}$/.test(code || "")) return null;
  const v = await env.CODES.get(await sha256hex(code), "json");
  return v && !v.off ? v : null;
}

async function allowed(request, env) {
  const m = /^Bearer (\S+)$/.exec(request.headers.get("Authorization") || "");
  return m ? codeOk(m[1], env) : null;
}

function newCode() {
  const abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
  const out = []; const buf = new Uint8Array(64);
  while (out.length < 24) {
    crypto.getRandomValues(buf);
    for (const b of buf) if (b < 248 && out.length < 24) out.push(abc[b % 62]);   // 248 = 4*62, no bias
  }
  return out.join("");
}

function hexBytes(h) { return new Uint8Array((h.match(/../g) || []).map((x) => parseInt(x, 16))); }

async function discordSigOk(request, body, env) {
  const sig = request.headers.get("X-Signature-Ed25519") || "", ts = request.headers.get("X-Signature-Timestamp") || "";
  if (!/^[0-9a-f]{128}$/.test(sig) || !ts || !/^[0-9a-f]{64}$/.test(env.DISCORD_PUBLIC_KEY || "")) return false;
  try {
    const key = await crypto.subtle.importKey("raw", hexBytes(env.DISCORD_PUBLIC_KEY), { name: "Ed25519" }, false, ["verify"]);
    return await crypto.subtle.verify({ name: "Ed25519" }, key, hexBytes(sig), new TextEncoder().encode(ts + body));
  } catch { return false; }
}

const json = (o) => new Response(JSON.stringify(o), { headers: { "Content-Type": "application/json" } });
const say = (text) => json({ type: 4, data: { content: text, flags: 64 } });   // 64 = only the caller sees it

async function discord(request, env, origin) {
  const body = await request.text();
  if (!(await discordSigOk(request, body, env))) return new Response("bad signature\n", { status: 401 });
  const i = JSON.parse(body);
  if (i.type === 1) return json({ type: 1 });   // ping from the developer portal
  if (i.type !== 2 || i.data?.name !== "betacode") return say("?");
  const ko = (i.locale || "").startsWith("ko");
  const m = i.member;
  if (i.guild_id !== env.DISCORD_GUILD_ID || !m) return say(ko ? "서버 안에서 써 주세요." : "Use this inside the server.");
  if (!(m.roles || []).includes(env.DISCORD_ROLE_ID)) return say(ko ? "베타테스터 역할이 있어야 받을 수 있어요." : "You need the beta tester role for a code.");
  const uid = m.user.id, code = newCode(), h = await sha256hex(code);
  const old = await env.CODES.get("uid:" + uid);
  await env.CODES.put(h, JSON.stringify({ name: "discord:" + (m.user.username || uid), uid, off: false }));
  await env.CODES.put("uid:" + uid, h);
  if (old && old !== h) await env.CODES.delete(old);
  const link = `${origin}/get/${code}`;
  return say(ko
    ? `베타 코드: \`${code}\`\n\n1. Beta 앱 받기: ${link}\n2. Beta Silver Palace Launcher > 설정 > 일반 > 베타 코드에 붙여 넣기\n\n남에게 보여 주지 마세요. 다시 /betacode를 치면 새 코드로 바뀌고 이 코드는 꺼져요.`
    : `Beta code: \`${code}\`\n\n1. Get the beta app: ${link}\n2. Paste the code in Beta Silver Palace Launcher > Settings > General > Beta code\n\nKeep it to yourself. Running /betacode again gives you a new code and turns this one off.`);
}

// every hour: switch off codes of members who left or no longer have the role
async function sweep(env) {
  if (!env.DISCORD_TOKEN || !env.DISCORD_GUILD_ID || !env.DISCORD_ROLE_ID) return;
  let cursor;
  do {
    const page = await env.CODES.list({ prefix: "uid:", cursor });
    for (const k of page.keys) {
      const uid = k.name.slice(4);
      const r = await fetch(`https://discord.com/api/v10/guilds/${env.DISCORD_GUILD_ID}/members/${uid}`,
        { headers: { Authorization: `Bot ${env.DISCORD_TOKEN}` } });
      let keep;
      if (r.status === 404) keep = false;
      else if (r.ok) keep = ((await r.json()).roles || []).includes(env.DISCORD_ROLE_ID);
      else continue;   // rate limit or discord trouble: try next hour
      if (keep) continue;
      const h = await env.CODES.get("uid:" + uid);
      const v = h && (await env.CODES.get(h, "json"));
      if (v && !v.off) await env.CODES.put(h, JSON.stringify({ ...v, off: true }));
    }
    cursor = page.list_complete ? undefined : page.cursor;
  } while (cursor);
}

// browser download of the newest beta app for the link the bot hands out
async function getApp(code, env) {
  if (!(await codeOk(code, env))) return new Response("beta code missing or not valid\n", { status: 401 });
  const mo = await env.BETA.get("manifest.json");
  const v = mo && (await mo.json()).app?.version;
  if (!v || !/^[0-9.]{3,20}$/.test(v)) return new Response("no beta app yet\n", { status: 404 });
  const obj = await env.BETA.get(`files/BetaSilverPalaceLauncher-${v}.zip`);
  if (!obj) return new Response("no beta app yet\n", { status: 404 });
  return new Response(obj.body, { headers: {
    "Content-Type": "application/zip", "Content-Length": String(obj.size), "Cache-Control": "private, no-store",
    "Content-Disposition": `attachment; filename="BetaSilverPalaceLauncher-${v}.zip"`, "Referrer-Policy": "no-referrer" } });
}

function parseRange(h, size) {
  const m = /^bytes=(\d*)-(\d*)$/.exec(h || "");
  if (!m || (m[1] === "" && m[2] === "")) return null;
  let start, end;
  if (m[1] === "") { start = Math.max(0, size - Number(m[2])); end = size - 1; }
  else { start = Number(m[1]); end = m[2] === "" ? size - 1 : Math.min(Number(m[2]), size - 1); }
  return start <= end && start < size ? { offset: start, length: end - start + 1 } : "bad";
}

export default {
  async scheduled(event, env, ctx) { ctx.waitUntil(sweep(env)); },

  async fetch(request, env) {
    const url = new URL(request.url);
    if (url.pathname === "/discord" && request.method === "POST") return discord(request, env, url.origin);
    if (request.method !== "GET" && request.method !== "HEAD") return new Response("method not allowed\n", { status: 405 });
    if (url.pathname.startsWith("/get/") && request.method === "GET") return getApp(url.pathname.slice(5), env);
    let key;
    if (url.pathname === "/v1/manifest") key = "manifest.json";
    else if (url.pathname.startsWith("/v1/file/")) key = "files/" + decodeURIComponent(url.pathname.slice(9));
    else return new Response("not found\n", { status: 404 });
    if (key.startsWith("files/") && !NAME.test(key.slice(6))) return new Response("not found\n", { status: 404 });
    if (!(await allowed(request, env))) return new Response("beta code missing or not valid\n", { status: 401 });

    const head = await env.BETA.head(key);
    if (!head) return new Response("not found\n", { status: 404 });
    const range = parseRange(request.headers.get("Range"), head.size);
    if (range === "bad") return new Response("bad range\n", { status: 416, headers: { "Content-Range": `bytes */${head.size}` } });
    const obj = request.method === "HEAD" ? head : await env.BETA.get(key, range ? { range } : undefined);
    const h = new Headers({
      "Content-Type": key.endsWith(".json") ? "application/json" : "application/octet-stream",
      "Accept-Ranges": "bytes",
      "Cache-Control": "private, no-store",
      "ETag": head.httpEtag,
    });
    if (range) {
      h.set("Content-Range", `bytes ${range.offset}-${range.offset + range.length - 1}/${head.size}`);
      h.set("Content-Length", String(range.length));
      return new Response(request.method === "HEAD" ? null : obj.body, { status: 206, headers: h });
    }
    h.set("Content-Length", String(head.size));
    return new Response(request.method === "HEAD" ? null : obj.body, { status: 200, headers: h });
  },
};
