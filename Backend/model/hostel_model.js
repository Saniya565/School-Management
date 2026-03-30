const mongoose = require('mongoose');

const RoomSchema = new mongoose.Schema({
    student: { type: String, required: true },
    room: { type: String, required: true },
    occupancy: { type: String, required: true },
});

const MealSchema = new mongoose.Schema({
    type: { type: String, required: true }, // Breakfast, Lunch, Dinner
    menu: { type: String, required: true },
    time: { type: String, required: true },
});

module.exports = {
    Room: mongoose.model('Room', RoomSchema),
    Meal: mongoose.model('Meal', MealSchema),
};
