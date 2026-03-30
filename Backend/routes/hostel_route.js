const express = require('express');
const router = express.Router();
const controller = require('../controller/hostel_controller');

// Rooms
router.get('/rooms', controller.getRooms);
router.post('/rooms', controller.addRoom);
router.delete('/rooms/:id', controller.deleteRoom);

// Meals
router.get('/meals', controller.getMeals);
router.post('/meals', controller.addMeal);
router.delete('/meals/:id', controller.deleteMeal);

module.exports = router;
