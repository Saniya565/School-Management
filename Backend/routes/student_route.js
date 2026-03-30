// routes/student.routes.js
const express = require("express");
const router = express.Router();
const studentController = require("../controller/student_controller");

// Routes
router.post("/add", studentController.addStudent);
router.get("/all", studentController.getStudents);
router.put("/attendance/:id", studentController.updateAttendance);

module.exports = router;
