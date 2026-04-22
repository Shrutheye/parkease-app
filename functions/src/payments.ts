import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import * as crypto from 'crypto';
const Razorpay = require('razorpay');

// Get credentials from firebase environment variables or fallbacks
const keyId = functions.config().razorpay?.key_id || 'rzp_test_SgY9jsWjQW3S7V';
const keySecret = functions.config().razorpay?.key_secret || 'z8QUG5IRjAThreRCYXmKZMBv';
const webhookSecret = functions.config().razorpay?.webhook_secret || 'dummy_webhook_secret';

const razorpay = new Razorpay({
  key_id: keyId,
  key_secret: keySecret,
});

export const createRazorpayOrder = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated.');
  }

  const { amount, receiptId } = data;

  if (!amount || !receiptId) {
    throw new functions.https.HttpsError('invalid-argument', 'Missing parameters.');
  }

  try {
    const options: any = {
      amount: amount * 100, // paise converter
      currency: "INR",
      receipt: receiptId,
      // The 60/40 Split Logic mathematically implemented for ParkEase Route Transfer
      /*
      transfers: [
        {
          account: "acc_linked_owner_123", // TODO: Replace dynamically with owner's linked ID from DB
          amount: Math.round(amount * 100 * 0.60), // EXACTLY 60% goes to the Owner
          currency: "INR",
          notes: { "split": "Owner Revenue Share" }
        }
      ]
      */
    };

    const order = await razorpay.orders.create(options);
    return {
      orderId: order.id,
      amount: order.amount,
      currency: order.currency
    };
  } catch (error) {
    console.error("Razorpay order creation error:", error);
    throw new functions.https.HttpsError('internal', 'Unable to create order.');
  }
});

export const verifyPayment = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated.');
  }

  const { razorpay_order_id, razorpay_payment_id, razorpay_signature, bookingId } = data;

  if (!razorpay_order_id || !razorpay_payment_id || !razorpay_signature || !bookingId) {
    throw new functions.https.HttpsError('invalid-argument', 'Missing parameters.');
  }

  const body = razorpay_order_id + "|" + razorpay_payment_id;
  const expectedSignature = crypto
    .createHmac('sha256', keySecret)
    .update(body.toString())
    .digest('hex');

  const isAuthentic = expectedSignature === razorpay_signature;

  if (isAuthentic) {
    await admin.firestore().collection('bookings').doc(bookingId).update({
      status: 'active',
      paymentId: razorpay_payment_id,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    return { status: 'success' };
  } else {
    throw new functions.https.HttpsError('invalid-argument', 'Payment signature is invalid.');
  }
});

export const razorpayWebhook = functions.https.onRequest(async (req, res) => {
  const secret = webhookSecret;
  const shasum = crypto.createHmac('sha256', secret);
  shasum.update(JSON.stringify(req.body));
  const digest = shasum.digest('hex');

  if (digest === req.headers['x-razorpay-signature']) {
    const event = req.body.event;
    console.log('Valid Webhook Event:', event);

    if (event === 'payment.captured') {
        const paymentEntity = req.body.payload.payment.entity;
        console.log(`Payment captured logic for ${paymentEntity.id}`);
    }

    res.status(200).send('OK');
  } else {
    console.warn('Webhook signature mismatch!');
    res.status(403).send('Invalid signature');
  }
});
