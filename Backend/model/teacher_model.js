const mongoose = require("mongoose");

const teacherSchema = new mongoose.Schema({
  name: { type: String, required: true },
  subject: { type: String, required: true },
  isPresent: { type: Boolean, default: false },
  leaveStatus: { type: String, enum: ["Approved", "Pending", null], default: null },
  classAssigned: { type: String, default: null },
}, { timestamps: true });

module.exports = mongoose.model("Teacher", teacherSchema);
