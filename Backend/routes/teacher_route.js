const express = require("express");
const router = express.Router();
const controller = require("../controller/teacher_controller");

router.post("/", controller.addTeacher);
router.get("/", controller.getTeachers);
router.put("/:id", controller.updateTeacher);
router.delete("/:id", controller.deleteTeacher);

module.exports = router;
