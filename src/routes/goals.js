const express = require('express');
const router = express.Router();

router.get('/', (req, res) => res.json({ success: true, message: 'Get goals - to be implemented' }));
router.post('/', (req, res) => res.json({ success: true, message: 'Create goal - to be implemented' }));
router.get('/:id', (req, res) => res.json({ success: true, message: 'Get goal by id - to be implemented' }));

module.exports = router;
