const { Announcement, Message, Notification } = require('../model/communication_model'); // Adjust path if needed

// ------------------- Announcements -------------------
exports.getAllAnnouncements = async (req, res) => {
  try {
    const announcements = await Announcement.find();
    res.json(announcements);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

exports.addAnnouncement = async (req, res) => {
  try {
    const { title, desc } = req.body;
    const newAnnouncement = new Announcement({ title, desc });
    await newAnnouncement.save();
    res.json(newAnnouncement);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// ------------------- Messages -------------------
exports.getAllMessages = async (req, res) => {
  try {
    const messages = await Message.find();
    res.json(messages);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

exports.addMessage = async (req, res) => {
  try {
    const { from, message } = req.body;
    const newMessage = new Message({ from, message });
    await newMessage.save();
    res.json(newMessage);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// ------------------- Notifications -------------------
exports.getAllNotifications = async (req, res) => {
  try {
    const notifications = await Notification.find();
    res.json(notifications);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

exports.addNotification = async (req, res) => {
  try {
    const { title, desc } = req.body;
    const newNotification = new Notification({ title, desc });
    await newNotification.save();
    res.json(newNotification);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};
