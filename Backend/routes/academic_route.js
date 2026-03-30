const express = require("express");
const router = express.Router();
const academicController = require("../controller/academic_controller");

// Routes
router.post("/", academicController.addAcademic);
router.get("/", academicController.getAcademic);

module.exports = router;
