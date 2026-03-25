require('dotenv').config();
const express = require('express');
const cors = require('cors');
const { GoogleGenerativeAI } = require('@google/generative-ai');

const app = express();
app.use(express.json());
app.use(cors()); // Allow all origins for dev

// Initialize Gemini with the API Key
const genAI = new GoogleGenerativeAI(process.env.GEMINI_API_KEY);

app.post('/api/split-bill', async (req, res) => {
  const { system, message } = req.body;
  try {
    // We use gemini-1.5-flash as it is blazing fast and has exactly what we need for parsing
    const model = genAI.getGenerativeModel({ model: "gemini-flash-latest" });

    // Combine system prompt and user message
    const prompt = `${system}\n\nUSER BILL DESCRIPTION:\n${message}`;

    const result = await model.generateContent(prompt);
    const response = await result.response;
    const text = response.text();

    res.json({ text });
  } catch (err) {
    console.error('Error hitting Gemini API:', err);
    res.status(500).json({ error: err.message });
  }
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`SplitAI (Gemini free tier) backend running on port ${PORT}`));
