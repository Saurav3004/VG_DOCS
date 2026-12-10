self.addEventListener('install', () => {
  console.log('Venture Global App installed')
})

self.addEventListener('activate', () => {
  console.log('Venture Global App activated')
})

self.addEventListener('fetch', (event) => {
  event.respondWith(fetch(event.request))
})
