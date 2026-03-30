const express = require("express");
const mongoose = require("mongoose");
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const cors = require("cors");
const bodyParser = require('body-parser');
const connectdb = require("./dbconnection");
const studentRoutes = require("./routes/student_route");
const academicRoutes = require("./routes/academic_route");
const teacherRoutes = require("./routes/teacher_route");
const examinationRoutes = require("./routes/examination_route");
const libraryRoutes = require("./routes/library_route");
const hostelRoutes = require('./routes/hostel_route');



const app = express();
const PORT = 4000;

// Connect DB
connectdb();

// Middleware
app.use(express.json());
app.use(bodyParser.json());
app.use(
  cors({
    origin: "*",
    methods: ["GET", "POST", "PUT", "DELETE", "OPTIONS"],
    allowedHeaders: ["Content-Type", "Authorization"],
  })
);

app.use("/api/students", studentRoutes);

// Import Routes

app.use("/api/academic", academicRoutes);


app.use("/api/teachers", teacherRoutes);
app.use('/api', examinationRoutes);
app.use("/api/library", libraryRoutes);
app.use('/api/hostel', hostelRoutes);


// Import controllers
const transportController = require("./controller/transport_controller");





// Routes
app.get("/api/routes", transportController.getRoutes);
app.post("/api/routes/add", transportController.addRoute);

// Vehicles
app.get("/api/vehicles", transportController.getVehicles);
app.post("/api/vehicles/add", transportController.addVehicle);

// Drivers
app.get("/api/drivers", transportController.getDrivers);
app.post("/api/drivers/add", transportController.addDriver);


app.use('/api', require('./routes/communication_route')); //communication_page

app.use('/api', require('./routes/finance_route'));


// Schema
const userSchema = new mongoose.Schema({
  userId: { type: String, required: true, unique: true },
  password: { type: String, required: true },
  role: {
    type: String,
    required: true,
    enum: ["Admin", "Teacher", "Student", "Parent", "Accountant"],
  },
});
const User = mongoose.model("User", userSchema);

// Register
app.post("/register", async (req, res) => {
  try {
    const { userId, password, role } = req.body;
    const hashedPassword = await bcrypt.hash(password, 10);
    const newUser = new User({ userId, password: hashedPassword, role });
    await newUser.save();
    res.status(201).json({ message: "User registered successfully" });
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

// Login
app.post("/login", async (req, res) => {
  try {
    const { userId, password, role } = req.body;
    const user = await User.findOne({ userId, role });
    if (!user) return res.status(404).json({ message: "User not found" });

    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch)
      return res.status(400).json({ message: "Invalid credentials" });

    const token = jwt.sign(
      { id: user._id, role: user.role },
      "SECRET_KEY",
      { expiresIn: "1h" }
    );
    res.json({ message: "Login successful", token, role: user.role });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Protected route
app.get("/dashboard", (req, res) => {
  res.json({ message: "Dashboard is working ✅" });
});

// Listen on all interfaces
app.listen(PORT, "0.0.0.0", () => {
  console.log(`🚀 Server running on http://0.0.0.0:${PORT}`);
});