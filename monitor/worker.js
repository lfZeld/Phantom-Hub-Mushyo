const json = (value, status = 200) => new Response(JSON.stringify(value), {
  status, headers: {"Content-Type": "application/json", "Cache-Control": "no-store"}
});
async function sha256(value) {
  const bytes = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(value));
  return Array.from(new Uint8Array(bytes), b => b.toString(16).padStart(2,"0")).join("");
}
async function deliver(env, message) {
  if (!env.DISCORD_BOT_TOKEN || !env.DISCORD_CHANNEL_ID) return false;
  const result = await fetch(`https://discord.com/api/v10/channels/${env.DISCORD_CHANNEL_ID}/messages`, {
    method:"POST",
    headers: {"Authorization": "Bot " + env.DISCORD_BOT_TOKEN, "Content-Type":"application/json"},
    body: JSON.stringify({...message, allowed_mentions: {parse: []}})
  });
  return result.ok;
}
export default {
  async fetch(request, env) {
    const path = new URL(request.url).pathname;
    if (path === "/" && request.method === "GET") return json({service:"Phantom Monitor",status:"online",version:"1.1"});
    if (request.method !== "POST") return json({error:"not_found"},404);
    try {
      if (path === "/test") {
        if (!env.MONITOR_TEST_KEY || request.headers.get("Authorization") !== "Bearer " + env.MONITOR_TEST_KEY) return json({error:"unauthorized"},401);
        return await deliver(env,{content:"🟢 Phantom Monitor — teste de conexão bem-sucedido."}) ? json({ok:true}) : json({error:"delivery_failed"},502);
      }
      if (path !== "/report") return json({error:"not_found"},404);
      if (!env.MONITOR_INVITE_HASH || !env.MONITOR_REPORT_LIMIT) return json({error:"not_configured"},503);
      const authorization = request.headers.get("Authorization") || "";
      const match = /^Bearer (PH-[A-Fa-f0-9]{24})$/.exec(authorization);
      if (!match || await sha256(match[1].toUpperCase()) !== env.MONITOR_INVITE_HASH.toLowerCase()) return json({error:"unauthorized"},401);
      const {success} = await env.MONITOR_REPORT_LIMIT.limit({key:"voluntary-report"});
      if (!success) return json({error:"rate_limited"},429);
      const reader = request.body?.getReader();
      if (!reader) return json({error:"invalid_body"},400);
      const chunks = [];
      let size = 0;
      while (true) {
        const {done,value} = await reader.read();
        if (done) break;
        size += value.byteLength;
        if (size > 1024) { await reader.cancel(); return json({error:"body_too_large"},413); }
        chunks.push(value);
      }
      const bytes = new Uint8Array(size);
      let offset = 0;
      for (const chunk of chunks) { bytes.set(chunk,offset); offset += chunk.byteLength; }
      let body;
      try { body = JSON.parse(new TextDecoder().decode(bytes)); } catch { return json({error:"invalid_body"},400); }
      if (!body || body.consent !== true || body.adult !== true || body.version !== "Loader" ||
          typeof body.username !== "string" || !/^[A-Za-z0-9_]{3,20}$/.test(body.username) ||
          typeof body.userId !== "string" || !/^[1-9][0-9]{0,19}$/.test(body.userId)) return json({error:"invalid_report"},400);
      const timestamp = new Date().toISOString();
      const sent = await deliver(env,{embeds:[{
        title:"🟢 Phantom Hub | Execution Log",
        color: 0x9B59FF,
        description:"Registro voluntário de testador adulto. Identidade informada pelo cliente, não verificada.",
        fields:[{
          name:"👤 Player Info",
          value:"User: " + body.username + "\nUser ID: " + body.userId + "\nVersion: Loader\nStatus: Executed"
        }],
        timestamp,
        footer:{text:"Phantom Hub • Monitor System"}
      }]});
      return sent ? json({ok:true}) : json({error:"delivery_failed"},502);
    } catch {
      return json({error:"server_error"},500);
    }
  }
};