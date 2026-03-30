// controllers/student.controller.js
const Student = require("../model/student_model");

// Add student
exports.addStudent = async (req, res) => {
  try {
    const { name, class: className, parent } = req.body;

    const student = new Student({
      name,
      class: className,
      parent,
    });

    await student.save();
    res.status(201).json({ message: "Student added successfully", student });
  } catch (error) {
    res.status(500).json({ message: "Error adding student", error });
  }
};

// Get all students
exports.getStudents = async (req, res) => {
  try {
    const students = await Student.find();
    res.status(200).json(students);
  } catch (error) {
    res.status(500).json({ message: "Error fetching students", error });
  }
};

// Mark attendance
exports.updateAttendance = async (req, res) => {
  try {
    const { id } = req.params;
    const { present } = req.body;

    const student = await Student.findByIdAndUpdate(
      id,
      { present },
      { new: true }
    );

    if (!student) {
      return res.status(404).json({ message: "Student not found" });
    }

    res.status(200).json({ message: "Attendance updated", student });
  } catch (error) {
    res.status(500).json({ message: "Error updating attendance", error });
  }
};
