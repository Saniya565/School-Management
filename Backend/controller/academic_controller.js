const Academic = require("../model/academic_model");

// ✅ Add new academic entry
exports.addAcademic = async (req, res) => {
  try {
    const { type, data } = req.body;
    const newItem = new Academic({ type, data });
    await newItem.save();
    res.status(201).json(newItem);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// ✅ Fetch all academic data
exports.getAcademic = async (req, res) => {
  try {
    const items = await Academic.find();
    res.json(items);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};
