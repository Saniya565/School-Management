const mongoose = require("mongoose");

const CatalogSchema = new mongoose.Schema({
  title: String,
  author: String,
  isbn: String,
});

const IssuedBookSchema = new mongoose.Schema({
  student: String,
  book: String,
  status: { type: String, enum: ["Issued", "Returned"] },
});

const FineSchema = new mongoose.Schema({
  student: String,
  amount: Number,
});

const ResourceSchema = new mongoose.Schema({
  title: String,
  link: String,
});

const LibrarySchema = new mongoose.Schema({
  catalog: [CatalogSchema],
  issuedBooks: [IssuedBookSchema],
  fines: [FineSchema],
  digitalResources: [ResourceSchema],
});

module.exports = mongoose.model("Library", LibrarySchema);
