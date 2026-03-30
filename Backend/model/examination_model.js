const mongoose = require('mongoose');

const ExamScheduleSchema = new mongoose.Schema({
    subject: { type: String, required: true },
    date: { type: String, required: true },
});

const GradingSchema = new mongoose.Schema({
    student: { type: String, required: true },
    subject: { type: String, required: true },
    grade: { type: String, required: true },
});

const ReportCardSchema = new mongoose.Schema({
    student: { type: String, required: true },
    remarks: { type: String },
});

const TranscriptSchema = new mongoose.Schema({
    student: { type: String, required: true },
    subjects: { type: String },
});

module.exports = {
    ExamSchedule: mongoose.model('ExamSchedule', ExamScheduleSchema),
    Grading: mongoose.model('Grading', GradingSchema),
    ReportCard: mongoose.model('ReportCard', ReportCardSchema),
    Transcript: mongoose.model('Transcript', TranscriptSchema),
};
