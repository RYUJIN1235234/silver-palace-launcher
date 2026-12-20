// beta file server for the Beta Silver Palace Launcher (Cloudflare Worker + R2 + KV).
// files live in the R2 bucket bound as BETA, codes in the KV namespace bound as CODES:
//   key = sha256(code) in hex, value = JSON {"name": "<who>", "off": false}
// GET /v1/manifest      manifest.json from the bucket
// GET /v1/file/<name>   one file from the bucket (Range works, so curl can resume)
// every request needs "Authorization: Bearer <code>". wrong or switched-off code -> 401.
// codes are only ever stored hashed. beta/codes.sh makes and switches them off.

const NAME = /^[A-Za-z0-9._-]{1,200}$/;

async function sha256hex(text) {
  const d = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(text));
  return [...new Uint8Array(d)].map((b) => b.toString(16).padStart(2, "0")).join("");
}

async function allowed(request, env) {
  const m = /^Bearer ([A-Za-z0-9_-]{8,128})$/.exec(request.headers.get("Authorization") || "");
  if (!m) return null;
  const v = await env.CODES.get(await sha256hex(m[1]), "json");
  return v && !v.off ? v : null;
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
  async fetch(request, env) {
    if (request.method !== "GET" && request.method !== "HEAD") return new Response("method not allowed\n", { status: 405 });
    const url = new URL(request.url);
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
