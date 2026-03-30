const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();
const messaging = admin.messaging();

// ─────────────────────────────────────────────────────────────────────────────
// SOS Listener — runs when a new SOS event is written to Firestore
// Fires a push notification to the linked partner
// ─────────────────────────────────────────────────────────────────────────────
exports.onSOSTriggered = functions.firestore
  .document("gardens/{gardenCode}/sos_events/{eventId}")
  .onCreate(async (snap, context) => {
    const { gardenCode } = context.params;
    const event = snap.data();

    if (event.processed) return null;

    try {
      // Get the garden document to find partnerUid
      const gardenDoc = await db.collection("gardens").doc(gardenCode).get();
      if (!gardenDoc.exists) {
        console.error(`Garden ${gardenCode} not found`);
        return null;
      }

      const { partnerUid, motherUid } = gardenDoc.data();

      if (!partnerUid) {
        console.log("No partner linked to this garden. SOS not forwarded.");
        return snap.ref.update({ processed: true, error: "no_partner" });
      }

      // Get the partner's FCM token
      const partnerDoc = await db.collection("users").doc(partnerUid).get();
      if (!partnerDoc.exists) {
        console.error(`Partner user ${partnerUid} not found`);
        return snap.ref.update({ processed: true, error: "partner_not_found" });
      }

      const { fcmToken, displayName: partnerName } = partnerDoc.data();

      // Get the mother's display name
      const motherDoc = await db.collection("users").doc(motherUid).get();
      const motherName = motherDoc.exists
        ? motherDoc.data().displayName
        : "Your partner";

      if (!fcmToken) {
        console.log("Partner FCM token not found. Skipping notification.");
        return snap.ref.update({ processed: true, error: "no_fcm_token" });
      }

      // Build the FCM message
      const message = {
        token: fcmToken,
        notification: {
          title: `🚨 ${motherName} needs you`,
          body: "She just sent a Lighthouse signal. Go to her now 🤍",
        },
        data: {
          type: "sos",
          gardenCode: gardenCode,
          motherUid: motherUid,
        },
        android: {
          priority: "high",
          notification: {
            channelId: "sos_channel",
            priority: "max",
            defaultSound: true,
            defaultVibrateTimings: true,
          },
        },
        apns: {
          payload: {
            aps: {
              sound: "default",
              badge: 1,
              contentAvailable: true,
            },
          },
        },
      };

      await messaging.send(message);
      console.log(`SOS notification sent to partner ${partnerUid}`);

      // Mark as processed
      return snap.ref.update({ processed: true, sentAt: admin.firestore.FieldValue.serverTimestamp() });
    } catch (error) {
      console.error("Error processing SOS event:", error);
      return snap.ref.update({ processed: true, error: error.message });
    }
  });

// ─────────────────────────────────────────────────────────────────────────────
// Daily Mood Summary — runs every day at 8 PM IST (2:30 PM UTC)
// Sends a gentle check-in reminder to the mother if no entry logged today
// ─────────────────────────────────────────────────────────────────────────────
exports.dailyMoodReminder = functions.pubsub
  .schedule("30 14 * * *")
  .timeZone("Asia/Kolkata")
  .onRun(async () => {
    const usersSnap = await db
      .collection("users")
      .where("role", "==", "mother")
      .where("fcmToken", "!=", null)
      .get();

    const sends = usersSnap.docs.map(async (doc) => {
      const { fcmToken, displayName } = doc.data();
      if (!fcmToken) return;

      const message = {
        token: fcmToken,
        notification: {
          title: "🌸 How's your garden today?",
          body: `Hi ${displayName}, take a moment to check in with yourself 🌱`,
        },
        data: { type: "daily_reminder" },
      };

      try {
        await messaging.send(message);
      } catch (e) {
        console.error(`Failed to send reminder to ${doc.id}:`, e.message);
      }
    });

    await Promise.allSettled(sends);
    console.log(`Daily reminders sent to ${usersSnap.size} mothers`);
    return null;
  });
