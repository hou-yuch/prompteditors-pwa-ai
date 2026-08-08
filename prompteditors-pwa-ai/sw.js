const CACHE="prompteditors-pwa-v18";
const ASSETS=["./styles.css","./semi-auto-core.js","./semi-auto-ui.js","./ai-split-ui.js","./manual-module-import-ui.js","./manual-ai-workflow-ui.js","./manifest.json","./icon.svg","./data/prompt-data.json","./data/scenario-intent-config.json","./data/Scenario-Intent-Config.json","./data/personal-prompt-store.json"];
self.addEventListener("install",event=>{
  event.waitUntil(caches.open(CACHE).then(cache=>cache.addAll(ASSETS)).then(()=>self.skipWaiting()));
});
self.addEventListener("activate",event=>{
  event.waitUntil(caches.keys().then(keys=>Promise.all(keys.filter(key=>key!==CACHE).map(key=>caches.delete(key)))).then(()=>self.clients.claim()));
});
self.addEventListener("fetch",event=>{
  if(event.request.method!=="GET")return;
  const url=new URL(event.request.url);
  if(event.request.mode==="navigate"||url.pathname==="/"||url.pathname.endsWith("/index.html")){
    event.respondWith(fetch(event.request,{cache:"no-store"}).catch(()=>caches.match("./index.html")));
    return;
  }
  event.respondWith(fetch(event.request).then(response=>{
    const copy=response.clone();
    caches.open(CACHE).then(cache=>cache.put(event.request,copy));
    return response;
  }).catch(()=>caches.match(event.request)));
});
