const express = require("express");
const router = express.Router();
const libraryController = require("../controller/library_controller");

router.get("/", libraryController.getLibrary);
router.post("/book", libraryController.addBook);
router.post("/issue", libraryController.addIssuedBook);
router.post("/fine", libraryController.addFine);
router.post("/resource", libraryController.addResource);
router.delete("/:type/:index", libraryController.deleteItem);

module.exports = router;
