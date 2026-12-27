/* Firebase Messaging service worker for background web notifications. */
importScripts(
  'https://www.gstatic.com/firebasejs/13.0.0/firebase-app-compat.js',
);
importScripts(
  'https://www.gstatic.com/firebasejs/13.0.0/firebase-messaging-compat.js',
);

firebase.initializeApp({
  apiKey: 'AIzaSyCAd0ye9vJIF0qaakLXCRi6SccxnU9b24I',
  appId: '1:489543846229:web:fa05370e96569ab6136c9e',
  messagingSenderId: '489543846229',
  projectId: 'ashur-official',
  authDomain: 'ashur-official.firebaseapp.com',
  storageBucket: 'ashur-official.firebasestorage.app',
});

firebase.messaging();
