const express = require('express');
const router = express.Router();

const {
  getAllAnnouncements,
  addAnnouncement,
  getAllMessages,
  addMessage,
  getAllNotifications,
  addNotification
} = require('../controller/communication_controller'); // Adjust path if needed

// ------------------- Announcements Routes -------------------
router.get('/announcements', getAllAnnouncements);
router.post('/announcements', addAnnouncement);

// ------------------- Messages Routes -------------------
router.get('/messages', getAllMessages);
router.post('/messages', addMessage);

// ------------------- Notifications Routes -------------------
router.get('/notifications', getAllNotifications);
router.post('/notifications', addNotification);

module.exports = router;
