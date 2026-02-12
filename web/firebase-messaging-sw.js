// web/firebase-messaging-sw.js
importScripts('https://www.gstatic.com/firebasejs/10.14.1/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.14.1/firebase-messaging-compat.js');

const firebaseConfig = {
  apiKey: "AIzaSyCLZ_YlFmraEnuUqQXFwvolgcGaBBLUVao",
  authDomain: "agro-market-and-advisory-app.firebaseapp.com",
  projectId: "agro-market-and-advisory-app",
  storageBucket: "agro-market-and-advisory-app.appspot.com",
  messagingSenderId: "820823879282",
  appId: "1:820823879282:web:54f3428b1b7bd827e15ceb",
  measurementId: "G-Y2N29ZJW7W"
};

firebase.initializeApp(firebaseConfig);
const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  console.log('[firebase-messaging-sw.js] Received background message ', payload);
  const notificationTitle = payload.notification.title;
  const notificationOptions = {
    body: payload.notification.body,
    icon: '/firebase-logo.png'
  };

  self.registration.showNotification(notificationTitle, notificationOptions);
});