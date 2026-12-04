const C='flash-v7';
self.addEventListener('install',e=>{self.skipWaiting()});
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==C).map(x=>caches.delete(x)))).then(()=>self.clients.claim())));
/* uvijek prvo s mreže, bez HTTP keša, da se nova verzija igre učita odmah; keš samo kad nema interneta */
self.addEventListener('fetch',e=>{const u=new URL(e.request.url);if(e.request.method!=='GET'||u.origin!==location.origin)return;
 const net=e.request.mode==='navigate'?fetch(u.href,{cache:'no-cache'}):fetch(e.request,{cache:'no-cache'});
 e.respondWith(net.then(r=>{const c=r.clone();caches.open(C).then(x=>x.put(e.request,c));return r}).catch(()=>caches.match(e.request).then(m=>m||caches.match('index.html'))))});
