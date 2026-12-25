// Phantom Tag presence (v2). Session-scoped opaque markers; no global list or logs.
const ttl = 65;
const hex64 = /^[a-f0-9]{64}$/;
const hex32 = /^[a-f0-9]{32}$/;
const json = (value, status=200) => new Response(JSON.stringify(value), {
  status, headers: {'content-type':'application/json; charset=utf-8','cache-control':'no-store'}
});
let schema;
const ensureSchema = env => {
  if (!schema) schema = env.DB.batch([
    env.DB.prepare('CREATE TABLE IF NOT EXISTS presence_admin (room TEXT NOT NULL, member TEXT NOT NULL, session TEXT NOT NULL, expires INTEGER NOT NULL, PRIMARY KEY(room,member,session))'),
    env.DB.prepare('CREATE INDEX IF NOT EXISTS presence_admin_room_expiry ON presence_admin(room,expires)')
  ]).catch(err => { schema=undefined; throw err; });
  return schema;
};
async function authorized(req, env) {
  const expected=env.PHANTOM_ADMIN_TOKEN;
  const header=req.headers.get('authorization') || '';
  if(typeof expected !== 'string' || expected.length<32 || !header.startsWith('Bearer ') || header.length>1024) return false;
  const encoder=new TextEncoder();
  const [a,b]=await Promise.all([crypto.subtle.digest('SHA-256',encoder.encode(expected)),crypto.subtle.digest('SHA-256',encoder.encode(header.slice(7)))]);
  const x=new Uint8Array(a),y=new Uint8Array(b);
  let diff=0;
  for(let i=0;i<x.length;i++) diff|=x[i]^y[i];
  return diff===0;
}
export default {
  async fetch(req, env) {
    const path=new URL(req.url).pathname;
    try {
      if(req.method==='GET' && path==='/health') {
        await ensureSchema(env);
        await env.DB.prepare('SELECT 1 FROM presence LIMIT 1').all();
        return json({ok:true,version:2});
      }
      if(req.method!=='POST' || !['/v1/presence','/v2/presence','/v2/admin'].includes(path)) return json({error:'not_found'},404);
      if(path==='/v2/admin' && !await authorized(req,env)) return json({error:'unauthorized'},401);
      const body=await req.text();
      if(body.length>512) return json({error:'invalid'},400);
      let data;
      try { data=JSON.parse(body); } catch { return json({error:'invalid'},400); }
      if(!data || typeof data.room!=='string' || !hex64.test(data.room)) return json({error:'invalid'},400);
      const {op,room,member,session}=data;
      const now=Math.floor(Date.now()/1000);
      if(path==='/v2/admin') {
        await ensureSchema(env);
        const {results}=await env.DB.prepare('SELECT member FROM presence WHERE room=? AND expires>? UNION SELECT member FROM presence_admin WHERE room=? AND expires>? LIMIT 150').bind(room,now,room,now).all();
        return json({ok:true,members:results.map(r=>r.member),ttl});
      }
      if(!['sync','leave'].includes(op) || typeof member!=='string' || !hex64.test(member) ||
          typeof session!=='string' || !hex32.test(session)) return json({error:'invalid'},400);
      if(path==='/v1/presence') {
        if(op==='leave') {
          await env.DB.prepare('DELETE FROM presence WHERE room=? AND member=? AND session=?').bind(room,member,session).run();
          return json({ok:true});
        }
        await env.DB.prepare('INSERT INTO presence(room,member,session,expires) VALUES(?,?,?,?) ON CONFLICT(room,member,session) DO UPDATE SET expires=excluded.expires').bind(room,member,session,now+ttl).run();
      } else {
        await ensureSchema(env);
        if(op==='sync' && (typeof data.publicTag!=='boolean' || typeof data.adminPresence!=='boolean')) return json({error:'invalid'},400);
        const publicQuery=op==='sync' && data.publicTag
          ? env.DB.prepare('INSERT INTO presence(room,member,session,expires) VALUES(?,?,?,?) ON CONFLICT(room,member,session) DO UPDATE SET expires=excluded.expires').bind(room,member,session,now+ttl)
          : env.DB.prepare('DELETE FROM presence WHERE room=? AND member=? AND session=?').bind(room,member,session);
        const adminQuery=op==='sync' && data.adminPresence
          ? env.DB.prepare('INSERT INTO presence_admin(room,member,session,expires) VALUES(?,?,?,?) ON CONFLICT(room,member,session) DO UPDATE SET expires=excluded.expires').bind(room,member,session,now+ttl)
          : env.DB.prepare('DELETE FROM presence_admin WHERE room=? AND member=? AND session=?').bind(room,member,session);
        await env.DB.batch([publicQuery,adminQuery]);
        if(op==='leave') return json({ok:true});
      }
      const {results}=await env.DB.prepare('SELECT DISTINCT member FROM presence WHERE room=? AND expires>? LIMIT 150').bind(room,now).all();
      return json({ok:true,members:results.map(r=>r.member),ttl});
    } catch { return json({error:'unavailable'},503); }
  },
  async scheduled(event,env) {
    await ensureSchema(env);
    const now=Math.floor(Date.now()/1000);
    await env.DB.batch([env.DB.prepare('DELETE FROM presence WHERE expires<=?').bind(now),env.DB.prepare('DELETE FROM presence_admin WHERE expires<=?').bind(now)]);
  }
};
