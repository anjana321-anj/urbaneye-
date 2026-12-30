/**
 * UrbanEye AI - Cloud Functions
 *  - sendPushOnNotification  US-63 push notification for every notification doc
 *  - truckArrivalAlert       US-27 garbage truck arrival alert (Sprint 5)
 *  - roadClosureAlert        US-39 road closure alert to nearby wards (Sprint 6)
 *  - slaEscalation           US-72 overdue reports -> Super Admin email + alert (Sprint 7)
 *
 * US-63 details:
 * The app writes one document to `notifications` for every status change,
 * assignment, merge or new report. This function sends that document as a
 * push notification to the user's phone (FCM). Tapping it opens the report
 * because `reportId` is sent in the data payload.
 *
 * Deploy:  cd functions && npm install && cd .. && firebase deploy --only functions
 * (Cloud Functions need the Firebase Blaze plan.)
 */
const { onDocumentCreated, onDocumentUpdated } = require("firebase-functions/v2/firestore");
const { onSchedule } = require("firebase-functions/v2/scheduler");
const { initializeApp } = require("firebase-admin/app");
const { getFirestore, Timestamp } = require("firebase-admin/firestore");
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

// ---------------------------------------------------------------------------
// US-27 Garbage truck arrival notification (Sprint 5)
// When the driver's phone updates trucks/{id} with a new position, citizens
// of the route wards who turned on "truck arrival alert" are notified once
// per trip when the truck is about 1 km or 10 minutes away from their home.
// The alert is written to `notifications`, so sendPushOnNotification pushes it.
// ---------------------------------------------------------------------------
const ALERT_METERS = 1000;
const ALERT_MINUTES = 10;
const DEFAULT_SPEED = 20 / 3.6; // 20 km/h in m/s when GPS gives no speed

function distanceMeters(lat1, lng1, lat2, lng2) {
  const R = 6371000;
  const toRad = (d) => (d * Math.PI) / 180;
  const dLat = toRad(lat2 - lat1);
  const dLng = toRad(lng2 - lng1);
  const a =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) * Math.sin(dLng / 2) ** 2;
  return 2 * R * Math.asin(Math.sqrt(a));
}

exports.truckArrivalAlert = onDocumentUpdated(
  { document: "trucks/{truckId}", region: "asia-south1" },
  async (event) => {
    const truck = event.data && event.data.after.data();
    if (!truck || !truck.onDuty || truck.latitude == null || !truck.tripId) return;
    const wards = truck.routeWards || [];
    if (wards.length === 0) return;

    const db = getFirestore();
    const speed = truck.speed && truck.speed > 1 ? truck.speed : DEFAULT_SPEED;

    // Firestore "in" accepts up to 30 values
    for (let i = 0; i < wards.length; i += 30) {
      const users = await db
        .collection("users")
        .where("truckAlerts", "==", true)
        .where("homeWard", "in", wards.slice(i, i + 30))
        .get();

      for (const doc of users.docs) {
        const u = doc.data();
        if (u.homeLatitude == null || u.homeLongitude == null) continue;
        const meters = distanceMeters(truck.latitude, truck.longitude, u.homeLatitude, u.homeLongitude);
        const minutes = Math.max(1, Math.round(meters / speed / 60));
        if (meters > ALERT_METERS && minutes > ALERT_MINUTES) continue;

        // one alert per citizen per trip: the id is fixed, create() fails if it exists
        const id = `truck_${truck.tripId}_${doc.id}`;
        try {
          await db.collection("notifications").doc(id).create({
            id,
            userId: doc.id,
            title: "Garbage truck is coming",
            body: `Truck ${truck.truckNumber} is about ${Math.round(meters)} m away - arriving in about ${minutes} min. Please bring your waste out.`,
            reportId: null,
            isRead: false,
            createdAt: Timestamp.now(),
          });
        } catch (err) {
          if (err.code !== 6 /* ALREADY_EXISTS */) console.error("Truck alert failed", err);
        }
      }
    }
  }
);

// ---------------------------------------------------------------------------
// US-39 Road closure and repair alerts (Sprint 6)
// When the Road Admin posts a closure, every citizen whose home ward is in
// `nearbyWards` gets a notification (pushed by sendPushOnNotification).
// ---------------------------------------------------------------------------
exports.roadClosureAlert = onDocumentCreated(
  { document: "road_closures/{closureId}", region: "asia-south1" },
  async (event) => {
    const closure = event.data && event.data.data();
    if (!closure) return;
    const wards = closure.nearbyWards || [];
    if (wards.length === 0) return;

    const db = getFirestore();
    const format = (ts) =>
      ts && ts.toDate ? ts.toDate().toISOString().substring(0, 10) : "";
    const title = `Road closed: ${closure.roadName}`;
    const body = `${closure.reason}. ${format(closure.startDate)} to ${format(closure.endDate)}. Please plan another route.`;

    for (let i = 0; i < wards.length; i += 30) {
      const users = await db
        .collection("users")
        .where("homeWard", "in", wards.slice(i, i + 30))
        .get();

      // a batch holds up to 500 writes
      let batch = db.batch();
      let count = 0;
      for (const doc of users.docs) {
        if (doc.get("role") !== "citizen") continue;
        const id = `closure_${event.params.closureId}_${doc.id}`;
        batch.set(db.collection("notifications").doc(id), {
          id,
          userId: doc.id,
          title,
          body,
          reportId: null,
          isRead: false,
          createdAt: Timestamp.now(),
        });
        count++;
        if (count === 450) {
          await batch.commit();
          batch = db.batch();
          count = 0;
        }
      }
      if (count > 0) await batch.commit();
    }
  }
);

// ---------------------------------------------------------------------------
// US-72 SLA deadlines and auto-escalation (Sprint 7)
// Every 30 minutes: open reports past their deadline (`dueAt`) that were not
// escalated yet are emailed to every Super Admin (Trigger Email extension,
// collection `mail`) and added to their notification centre. The app also
// shows them as "Overdue" and as an alert on the Super Admin dashboard.
// ---------------------------------------------------------------------------
const OPEN = ["submitted", "verified", "assigned", "in_progress", "forwarded"];

exports.slaEscalation = onSchedule(
  { schedule: "every 30 minutes", region: "asia-south1", timeZone: "Asia/Kathmandu" },
  async () => {
    const db = getFirestore();
    const late = await db
      .collection("reports")
      .where("escalated", "==", false)
      .where("dueAt", "<", Timestamp.now())
      .limit(100) // keeps one batch under 500 writes
      .get();
    const reports = late.docs.filter((d) => OPEN.includes(d.get("status")));
    if (reports.length === 0) return;

    const admins = await db.collection("users").where("role", "==", "super_admin").get();
    const emails = admins.docs.map((a) => a.get("email")).filter((e) => !!e);

    const rows = reports
      .map((d) => {
        const r = d.data();
        const due = r.dueAt.toDate().toISOString().replace("T", " ").substring(0, 16);
        return `<li><b>${r.trackingId}</b> - ${r.subCategory} (ward ${r.ward}), due ${due} UTC, status ${r.status}</li>`;
      })
      .join("");

    const batch = db.batch();
    if (emails.length > 0) {
      batch.set(db.collection("mail").doc(), {
        to: emails,
        message: {
          subject: `UrbanEye: ${reports.length} report(s) past the deadline`,
          html: `<p>These reports were not resolved in time and are escalated to you:</p><ul>${rows}</ul>`,
        },
      });
    }
    for (const admin of admins.docs) {
      for (const d of reports) {
        const id = `sla_${d.id}_${admin.id}`;
        batch.set(db.collection("notifications").doc(id), {
          id,
          userId: admin.id,
          title: "Overdue report escalated",
          body: `${d.get("trackingId")} is past its deadline (${d.get("subCategory")}, ward ${d.get("ward")}).`,
          reportId: d.id,
          isRead: false,
          createdAt: Timestamp.now(),
        });
      }
    }
    for (const d of reports) {
      batch.update(d.ref, { escalated: true, escalatedAt: Timestamp.now() });
    }
    await batch.commit();
  }
);
