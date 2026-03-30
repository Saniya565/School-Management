const Library = require("../model/library_model");

// Get Library Data
exports.getLibrary = async (req, res) => {
  try {
    let library = await Library.findOne();
    if (!library) {
      library = await Library.create({
        catalog: [],
        issuedBooks: [],
        fines: [],
        digitalResources: []
      });
    }
    res.json(library);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// Add Book to Catalog
exports.addBook = async (req, res) => {
  try {
    const { title, author, isbn } = req.body;
    let library = await Library.findOne();
    library.catalog.push({ title, author, isbn });
    await library.save();
    res.json(library);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// Add Issued/Return Record
exports.addIssuedBook = async (req, res) => {
  try {
    const { student, book, status } = req.body;
    let library = await Library.findOne();
    library.issuedBooks.push({ student, book, status });
    await library.save();
    res.json(library);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// Add Fine
exports.addFine = async (req, res) => {
  try {
    const { student, amount } = req.body;
    let library = await Library.findOne();
    library.fines.push({ student, amount });
    await library.save();
    res.json(library);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// Add Digital Resource
exports.addResource = async (req, res) => {
  try {
    const { title, link } = req.body;
    let library = await Library.findOne();
    library.digitalResources.push({ title, link });
    await library.save();
    res.json(library);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// Delete item (by type & index)
exports.deleteItem = async (req, res) => {
  try {
    const { type, index } = req.params;
    let library = await Library.findOne();

    if (!library[type]) {
      return res.status(400).json({ error: "Invalid type" });
    }

    library[type].splice(index, 1);
    await library.save();
    res.json(library);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};
