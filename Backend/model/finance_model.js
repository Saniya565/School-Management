const mongoose = require('mongoose');

// ---------------- Fee Collection Schema ----------------
const FeeCollectionSchema = new mongoose.Schema({
  studentName: { type: String, required: true },
  amount: { type: Number, required: true },
  status: { type: String, enum: ['Paid', 'Pending'], required: true }
}, { timestamps: true });

const FeeCollection = mongoose.model('FeeCollection', FeeCollectionSchema);

// ---------------- Online Payments Schema ----------------
const OnlinePaymentSchema = new mongoose.Schema({
  studentName: { type: String, required: true },
  amount: { type: Number, required: true },
  transactionId: { type: String, required: true },
  date: { type: Date, default: Date.now }
}, { timestamps: true });

const OnlinePayment = mongoose.model('OnlinePayment', OnlinePaymentSchema);

// ---------------- Reminders Schema ----------------
const ReminderSchema = new mongoose.Schema({
  type: { type: String, required: true }, // Fee Reminder / Email Alert
  message: { type: String, required: true },
  sent: { type: Boolean, default: false }
}, { timestamps: true });

const Reminder = mongoose.model('Reminder', ReminderSchema);

// ---------------- Accounting Schema ----------------
const AccountingSchema = new mongoose.Schema({
  totalIncome: { type: Number, default: 0 },
  expenses: { type: Number, default: 0 },
  netBalance: { type: Number, default: 0 }
}, { timestamps: true });

const Accounting = mongoose.model('Accounting', AccountingSchema);

module.exports = { FeeCollection, OnlinePayment, Reminder, Accounting };
