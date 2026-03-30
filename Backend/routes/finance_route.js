const express = require('express');
const router = express.Router();

const {
  getAllFeeCollections,
  addFeeCollection,
  getAllOnlinePayments,
  addOnlinePayment,
  getAllReminders,
  addReminder,
  getAccounting,
  updateAccounting
} = require('../controller/finance_controller');

// ---------------- Fee Collection ----------------
router.get('/fee-collection', getAllFeeCollections);
router.post('/fee-collection', addFeeCollection);

// ---------------- Online Payments ----------------
router.get('/online-payments', getAllOnlinePayments);
router.post('/online-payments', addOnlinePayment);

// ---------------- Reminders ----------------
router.get('/reminders', getAllReminders);
router.post('/reminders', addReminder);

// ---------------- Accounting ----------------
router.get('/accounting', getAccounting);
router.put('/accounting', updateAccounting);

module.exports = router;
