// Phantom Tag presence. Only session-scoped opaque markers, no global list or logs.
const ttl = 65;
const hex64 = /^[a-f0-9]{64}$/;
const hex32 = /^[a-f0-9]{32}$/;
const json = (value, status=200) => new Response(JSON.stringify(value), {
  status, headers: {'content-type':'application/json; charset=utf-8','cache-control':'no-store'}
});
export default {
  async fetch(req, env) {
    const path = new URL(req.url).pathname;
    if(req.method === 'GET' && path === '/health') {
      try { await env.DB.prepare('SELECT 1 FROM presence LIMIT 1').all(); return json({ok:true,version:1}); }
      catch { return json({ok:false},503); }
    }
    if(req.method !== 'POST' || path !== '/v1/presence') return json({error:'not_found'},404);
    try {
      const body = await req.text();
      if(body.length > 512) return json({error:'invalid'},400);
      const {op,room,member,session} = JSON.parse(body);
      if(!['sync','leave'].includes(op) || typeof room !== 'string' || !hex64.test(room) ||
          typeof member !== 'string' || !hex64.test(member) || typeof session !== 'string' || !hex32.test(session)) return json({error:'invalid'},400);
      const now = Math.floor(Date.now()/1000);
      if(op === 'leave') {
        await env.DB.prepare('DELETE FROM presence WHERE room=? AND member=? AND session=?').bind(room,member,session).run();
        return json({ok:true});
      }
      await env.DB.prepare('INSERT INTO presence(room,member,session,expires) VALUES(?,?,?,?) ON CONFLICT(room,member,session) DO UPDATE SET expires=excluded.expires').bind(room,member,session,now+ttl).run();
      const {results} = await env.DB.prepare('SELECT DISTINCT member FROM presence WHERE room=? AND expires>? LIMIT 150').bind(room,now).all();
      return json({ok:true,members:results.map(r=>r.member),ttl});
    } catch { return json({error:'unavailable'},503); }
  },
  async scheduled(event,env) {
    await env.DB.prepare('DELETE FROM presence WHERE expires<=?').bind(Math.floor(Date.now()/1000)).run();
  }
};
