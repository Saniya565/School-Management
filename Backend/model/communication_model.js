const mongoose = require('mongoose');

// ------------------- Announcement Schema -------------------
const AnnouncementSchema = new mongoose.Schema({
  title: { type: String, required: true },
  desc: { type: String, required: true },
}, { timestamps: true });

const Announcement = mongoose.model('Announcement', AnnouncementSchema);

// ------------------- Message Schema -------------------
const MessageSchema = new mongoose.Schema({
  from: { type: String, required: true },
  message: { type: String, required: true },
}, { timestamps: true });

const Message = mongoose.model('Message', MessageSchema);

// ------------------- Notification Schema -------------------
const NotificationSchema = new mongoose.Schema({
  title: { type: String, required: true },
  desc: { type: String, required: true },
}, { timestamps: true });

const Notification = mongoose.model('Notification', NotificationSchema);

// Export all models
module.exports = {
  Announcement,
  Message,
  Notification,
};
