import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

// Calculate and update the average rating of a parking spot
export const averageRating = functions.firestore
  .document('reviews/{reviewId}')
  .onWrite(async (change, context) => {
    // Get the data
    const reviewData = change.after.exists ? change.after.data() : change.before.data();
    if (!reviewData || !reviewData.spotId) return;

    const spotId = reviewData.spotId;

    try {
      const db = admin.firestore();
      
      // Query all reviews for this spot
      const reviewsSnapshot = await db
        .collection('reviews')
        .where('spotId', '==', spotId)
        .get();

      let totalRating = 0;
      const count = reviewsSnapshot.size;

      if (count === 0) {
        // No reviews left
        await db.collection('parking_spots').doc(spotId).update({
          averageRating: 0,
          totalReviews: 0
        });
        return;
      }

      reviewsSnapshot.forEach(doc => {
        const data = doc.data();
        totalRating += (data.rating || 0);
      });

      const avgRating = totalRating / count;

      // Update the spot document
      await db.collection('parking_spots').doc(spotId).update({
        averageRating: avgRating,
        totalReviews: count,
        updatedAt: admin.firestore.FieldValue.serverTimestamp()
      });

      console.log(`Updated average rating for spot ${spotId} to ${avgRating} based on ${count} reviews.`);
    } catch (error) {
      console.error('Error updating average rating:', error);
    }
  });
