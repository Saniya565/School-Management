const transportController = require("../controller/transport_controller");

router.get("/routes", transportController.getRoutes);
router.post("/routes/add", transportController.addRoute);

router.get("/vehicles", transportController.getVehicles);
router.post("/vehicles/add", transportController.addVehicle);

router.get("/drivers", transportController.getDrivers);
router.post("/drivers/add", transportController.addDriver);
