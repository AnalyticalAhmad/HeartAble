importScripts(
  'https://www.gstatic.com/firebasejs/9.10.0/firebase-app-compat.js',
);
importScripts(
  'https://www.gstatic.com/firebasejs/9.10.0/firebase-messaging-compat.js',
);

firebase.initializeApp({
  apiKey: 'AIzaSyDPHElxYHwaT8RYrGoe6cQevS_36zPQyXA',
  appId: '1:1097094159797:web:043085335abb48a8d24dfc',
  messagingSenderId: '1097094159797',
  projectId: 'heartable-9ba2f',
  authDomain: 'heartable-9ba2f.firebaseapp.com',
  storageBucket: 'heartable-9ba2f.firebasestorage.app',
});

firebase.messaging();
