const { Route, Vehicle, Driver } = require("../model/transport_model");

// ------------------ ROUTES CONTROLLER ------------------
exports.getRoutes = async (req, res) => {
    try {
        const routes = await Route.find();
        res.json(routes);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

exports.addRoute = async (req, res) => {
    try {
        const { name, start, end } = req.body;
        const newRoute = new Route({ name, start, end });
        await newRoute.save();
        res.status(201).json(newRoute);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

// ------------------ VEHICLES CONTROLLER ------------------
exports.getVehicles = async (req, res) => {
    try {
        const vehicles = await Vehicle.find();
        res.json(vehicles);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

exports.addVehicle = async (req, res) => {
    try {
        const { number, type, location } = req.body;
        const newVehicle = new Vehicle({ number, type, location });
        await newVehicle.save();
        res.status(201).json(newVehicle);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

// ------------------ DRIVERS CONTROLLER ------------------
exports.getDrivers = async (req, res) => {
    try {
        const drivers = await Driver.find();
        res.json(drivers);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

exports.addDriver = async (req, res) => {
    try {
        const { name, license, contact } = req.body;
        const newDriver = new Driver({ name, license, contact });
        await newDriver.save();
        res.status(201).json(newDriver);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};
