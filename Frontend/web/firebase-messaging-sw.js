importScripts('https://www.gstatic.com/firebasejs/9.0.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/9.0.0/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: "AIzaSyCngWhqxgVuByHAHJx0NZCuf7_f6y1Fkrk",
  authDomain: "penny-wise-d387a.firebaseapp.com",
  projectId: "penny-wise-d387a",
  storageBucket: "penny-wise-d387a.firebasestorage.app",
  messagingSenderId: "689116679182",
  appId: "1:689116679182:web:54198857d32a6d3903c05f"
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage(function(payload) {
  console.log('Received background message ', payload);
  
  const notificationTitle = payload.notification.title;
  const notificationOptions = {
    body: payload.notification.body,
    icon: '/icons/Icon-192.png'
  };

  self.registration.showNotification(notificationTitle, notificationOptions);
});