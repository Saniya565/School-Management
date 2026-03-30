const express = require('express');
const router = express.Router();
const controller = require('../controller/examination_controller');

// Exam Schedule
router.get('/exams', controller.getExams);
router.post('/exams', controller.addExam);

// Grading
router.get('/grades', controller.getGrades);
router.post('/grades', controller.addGrade);

// Report Cards
router.get('/report-cards', controller.getReportCards);
router.post('/report-cards', controller.addReportCard);

// Transcripts
router.get('/transcripts', controller.getTranscripts);
router.post('/transcripts', controller.addTranscript);

module.exports = router;
