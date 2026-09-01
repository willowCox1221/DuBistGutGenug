const express = require('express');
const cors = require('cors');
const { MongoClient } = require('mongodb');
require('dotenv').config();
const { createChatMessage } = require('./models/chat');

const app = express();

app.use(cors());
app.use(express.json());

const client = new MongoClient(process.env.MONGODB_URI);

let messagesCollection;

// ---------------------------------------------------------
// POST: Save a message
// ---------------------------------------------------------
app.post('/messages', async (req, res) => {
    try {
        const { conversationId, role, text, timestamp } = req.body;

        if (!conversationId || !role || !text) {
        return res.status(400).json({
            error: 'conversationId, role, and text are required'
        });
        }

        const message = createChatMessage({
        conversationId,
        role,
        text,
        timestamp
        });

        const result = await messagesCollection.insertOne(message);

        res.status(201).json({
        id: result.insertedId,
        ...message
        });
    } catch (error) {
        console.error('Error saving message:', error);

        res.status(500).json({
        error: 'Failed to save message'
        });
    }
});

// ---------------------------------------------------------
// GET: Load messages for a conversation
// ---------------------------------------------------------
app.get('/messages/:conversationId', async (req, res) => {
    try {
        const { conversationId } = req.params;

        const messages = await messagesCollection
        .find({ conversationId })
        .sort({ timestamp: 1 })
        .toArray();

        res.json(messages);
    } catch (error) {
        console.error('Error loading messages:', error);

        res.status(500).json({
        error: 'Failed to load messages'
        });
    }
});

// ---------------------------------------------------------
// Start server and connect to MongoDB
// ---------------------------------------------------------
async function startServer() {
    try {
        await client.connect();

        const database = client.db('ChatHistory');

        messagesCollection = database.collection('Chat');

        console.log('Connected to MongoDB');

        const port = process.env.PORT || 3000;

        app.listen(port, () => {
        console.log(`Server running on port ${port}`);
        });
    } catch (error) {
        console.error('MongoDB connection failed:', error);
    }
}

startServer();