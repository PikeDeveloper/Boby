#!/usr/bin/env python3
"""Genera build/web/sw.js con precache de todos los archivos del build.

Uso: python3 tool/generate_sw.py   (después de `flutter build web`)
"""
import json
import os
import sys
import time

ROOT = "build/web"
OUT = os.path.join(ROOT, "sw.js")

if not os.path.isdir(ROOT):
    sys.exit("build/web no existe. Corre `flutter build web` primero.")

files = []
for dirpath, _, filenames in os.walk(ROOT):
    for name in filenames:
        if name == "sw.js":
            continue
        rel = os.path.relpath(os.path.join(dirpath, name), ROOT).replace(os.sep, "/")
        files.append("/" + rel)
files.sort()

cache_name = "boby-pwa-" + str(int(time.time()))

sw = """'use strict';

const CACHE = %s;
const FILES = %s;

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE).then((cache) => cache.addAll(FILES)).then(() => self.skipWaiting())
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(keys.filter((k) => k !== CACHE).map((k) => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', (event) => {
  const { request } = event;
  if (request.method !== 'GET') return;

  // Navegaciones: servir siempre index.html (SPA)
  if (request.mode === 'navigate') {
    event.respondWith(
      caches.match('/index.html').then((hit) => hit || fetch(request))
    );
    return;
  }

  event.respondWith(
    caches.match(request, { ignoreSearch: true }).then((hit) => {
      if (hit) return hit;
      return fetch(request).then((res) => {
        if (res.ok && new URL(request.url).origin === location.origin) {
          const clone = res.clone();
          caches.open(CACHE).then((cache) => cache.put(request, clone));
        }
        return res;
      }).catch(() => caches.match(request));
    })
  );
});
""" % (json.dumps(cache_name), json.dumps(files))

with open(OUT, "w") as f:
    f.write(sw)

print(f"sw.js generado: {len(files)} archivos en precache ({os.path.getsize(OUT)} bytes)")
