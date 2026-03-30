const { ExamSchedule, Grading, ReportCard, Transcript } = require('../model/examination_model');

// ---------------- Exam Schedule ----------------
exports.getExams = async (req, res) => {
    const exams = await ExamSchedule.find();
    res.json(exams);
};

exports.addExam = async (req, res) => {
    const exam = new ExamSchedule(req.body);
    await exam.save();
    res.json(exam);
};

// ---------------- Grading ----------------
exports.getGrades = async (req, res) => {
    const grades = await Grading.find();
    res.json(grades);
};

exports.addGrade = async (req, res) => {
    const grade = new Grading(req.body);
    await grade.save();
    res.json(grade);
};

// ---------------- Report Cards ----------------
exports.getReportCards = async (req, res) => {
    const reportCards = await ReportCard.find();
    res.json(reportCards);
};

exports.addReportCard = async (req, res) => {
    const reportCard = new ReportCard(req.body);
    await reportCard.save();
    res.json(reportCard);
};

// ---------------- Transcripts ----------------
exports.getTranscripts = async (req, res) => {
    const transcripts = await Transcript.find();
    res.json(transcripts);
};

exports.addTranscript = async (req, res) => {
    const transcript = new Transcript(req.body);
    await transcript.save();
    res.json(transcript);
};
