import * as admin from 'firebase-admin';
import * as payments from './payments';
import * as notifications from './notifications';
import * as reviews from './reviews';

admin.initializeApp();

// Export the payment functions
export const createRazorpayOrder = payments.createRazorpayOrder;
export const verifyPayment = payments.verifyPayment;
export const razorpayWebhook = payments.razorpayWebhook;

export const onBookingCreated = notifications.onBookingCreated;
export const expireBookings = notifications.expireBookings;

export const averageRating = reviews.averageRating;
