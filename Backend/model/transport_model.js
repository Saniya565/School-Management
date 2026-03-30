const mongoose = require("mongoose");

// ------------------ ROUTE MODEL ------------------
const RouteSchema = new mongoose.Schema({
    name: { type: String, required: true },
    start: { type: String, required: true },
    end: { type: String, required: true },
}, { timestamps: true });

const Route = mongoose.model("Route", RouteSchema);

// ------------------ VEHICLE MODEL ------------------
const VehicleSchema = new mongoose.Schema({
    number: { type: String, required: true },
    type: { type: String, required: true },
    location: { type: String },
}, { timestamps: true });

const Vehicle = mongoose.model("Vehicle", VehicleSchema);

// ------------------ DRIVER MODEL ------------------
const DriverSchema = new mongoose.Schema({
    name: { type: String, required: true },
    license: { type: String, required: true },
    contact: { type: String, required: true },
}, { timestamps: true });

const Driver = mongoose.model("Driver", DriverSchema);

// ------------------ EXPORT MODELS ------------------
module.exports = {
    Route,
    Vehicle,
    Driver
};
