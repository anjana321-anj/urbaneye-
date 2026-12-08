/**
 * Urban Eye - Cloud Function for US-63 (push notifications on status updates)
 *
 * The app writes one document to `notifications` for every status change,
 * assignment, merge or new report. This function sends that document as a
 * push notification to the user's phone (FCM). Tapping it opens the report
 * because `reportId` is sent in the data payload.
 *
 * Deploy:  cd functions && npm install && cd .. && firebase deploy --only functions
 * (Cloud Functions need the Firebase Blaze plan.)
 */
const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const { initializeApp } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");
const { getMessaging } = require("firebase-admin/messaging");

initializeApp();

exports.sendPushOnNotification = onDocumentCreated(
  { document: "notifications/{id}", region: "asia-south1" },
  async (event) => {
    const n = event.data && event.data.data();
    if (!n || !n.userId) return;

    const user = await getFirestore().collection("users").doc(n.userId).get();
    const token = user.exists ? user.get("fcmToken") : null;
    if (!token) return;

    try {
      await getMessaging().send({
        token,
        notification: { title: n.title || "Urban Eye", body: n.body || "" },
        data: { reportId: n.reportId || "" },
        android: {
          priority: "high",
          notification: { channelId: "urban_eye_updates" },
        },
        apns: { payload: { aps: { sound: "default" } } },
      });
    } catch (err) {
      // token expired / app uninstalled: remove it so we stop trying
      if (err.code === "messaging/registration-token-not-registered") {
        await user.ref.update({ fcmToken: null });
      } else {
        console.error("Push failed", err);
      }
    }
  }
);
