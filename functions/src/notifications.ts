import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

// Trigger when a new booking is created to notify the spot owner
export const onBookingCreated = functions.firestore
  .document('bookings/{bookingId}')
  .onCreate(async (snap, context) => {
    const bookingData = snap.data();
    if (!bookingData) return;

    const ownerId = bookingData.ownerId;
    if (!ownerId) return;

    try {
      // Get the owner's FCM token
      const ownerDoc = await admin.firestore().collection('users').doc(ownerId).get();
      if (!ownerDoc.exists) return;

      const ownerData = ownerDoc.data();
      const fcmToken = ownerData?.fcmToken;

      if (!fcmToken) {
        console.log(`No FCM token found for user ${ownerId}`);
        return;
      }

      // Send the notification
      const payload = {
        notification: {
          title: 'New Booking Request! 🚗',
          body: `Someone booked a spot with you. Total amount: ₹${bookingData.totalAmount}`,
        },
        data: {
          type: 'booking_created',
          bookingId: context.params.bookingId,
        },
        token: fcmToken,
      };

      await admin.messaging().send(payload);
      console.log(`Successfully sent notification to owner ${ownerId}`);
    } catch (error) {
      console.error('Error sending booking notification:', error);
    }
  });

// Scheduled cron job to check and expire old/pending bookings
// Runs every 30 minutes
export const expireBookings = functions.pubsub.schedule('every 30 minutes').onRun(async (context) => {
  console.log('Running expire bookings cleanup task...');
  
  try {
    const now = admin.firestore.Timestamp.now();
    
    // Find all active bookings where endTime is in the past
    // NOTE: Requires a composite index on status and endTime
    const snapshot = await admin.firestore()
        .collection('bookings')
        .where('status', '==', 'active')
        .where('endTime', '<=', now)
        .get();

    if (snapshot.empty) {
        console.log('No expired bookings found.');
        return null;
    }

    const batch = admin.firestore().batch();
    let count = 0;

    snapshot.docs.forEach((doc) => {
        batch.update(doc.ref, {
            status: 'completed',
            updatedAt: admin.firestore.FieldValue.serverTimestamp()
        });
        count++;

        // Notify user about completion optionally
        // (Skipped full implementation here for brevity)
    });

    await batch.commit();
    console.log(`Successfully expired ${count} bookings to 'completed'.`);
  } catch (error) {
    console.error('Error expiring bookings:', error);
  }
  return null;
});
