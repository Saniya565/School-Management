const { FeeCollection, OnlinePayment, Reminder, Accounting } = require('../model/finance_model');

// ---------------- Fee Collection ----------------
exports.getAllFeeCollections = async (req, res) => {
  try {
    const data = await FeeCollection.find();
    res.json(data);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

exports.addFeeCollection = async (req, res) => {
  try {
    const { studentName, amount, status } = req.body;
    const newEntry = new FeeCollection({ studentName, amount, status });
    await newEntry.save();
    res.json(newEntry);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// ---------------- Online Payments ----------------
exports.getAllOnlinePayments = async (req, res) => {
  try {
    const data = await OnlinePayment.find();
    res.json(data);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

exports.addOnlinePayment = async (req, res) => {
  try {
    const { studentName, amount, transactionId } = req.body;
    const newEntry = new OnlinePayment({ studentName, amount, transactionId });
    await newEntry.save();
    res.json(newEntry);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// ---------------- Reminders ----------------
exports.getAllReminders = async (req, res) => {
  try {
    const data = await Reminder.find();
    res.json(data);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

exports.addReminder = async (req, res) => {
  try {
    const { type, message, sent } = req.body;
    const newEntry = new Reminder({ type, message, sent });
    await newEntry.save();
    res.json(newEntry);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// ---------------- Accounting ----------------
exports.getAccounting = async (req, res) => {
  try {
    const data = await Accounting.findOne();
    res.json(data);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

exports.updateAccounting = async (req, res) => {
  try {
    const { totalIncome, expenses, netBalance } = req.body;
    let accounting = await Accounting.findOne();
    if (!accounting) {
      accounting = new Accounting({ totalIncome, expenses, netBalance });
    } else {
      accounting.totalIncome = totalIncome;
      accounting.expenses = expenses;
      accounting.netBalance = netBalance;
    }
    await accounting.save();
    res.json(accounting);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};
