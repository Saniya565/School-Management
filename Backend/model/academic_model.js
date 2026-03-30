const mongoose = require("mongoose");

const academicSchema = new mongoose.Schema({
  type: { type: String, required: true }, // Class, Timetable, Assignment, Curriculum
  data: { type: Object, required: true }, // Store details dynamically
}, { timestamps: true });

module.exports = mongoose.model("Academic", academicSchema);
