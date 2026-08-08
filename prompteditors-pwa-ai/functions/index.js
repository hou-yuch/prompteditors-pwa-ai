const { onRequest } = require("firebase-functions/v2/https");
const { callOpenAiSplit } = require("./ai-split-core");

exports.api = onRequest(
  {
    region: "asia-east1",
    timeoutSeconds: 60,
    memory: "256MiB"
  },
  async (req, res) => {
    if (req.method !== "POST") {
      res.set("Allow", "POST");
      res.status(405).send("Method Not Allowed");
      return;
    }

    try {
      const result = await callOpenAiSplit({
        prompt: req.body?.prompt,
        promptData: req.body?.promptData,
        apiKey: process.env.OPENAI_API_KEY,
        model: process.env.OPENAI_MODEL || "gpt-5-mini"
      });
      res.status(200).json(result);
    } catch (error) {
      console.error(error);
      res.status(500).json({
        error: "AI_SPLIT_FAILED",
        message: error.message || String(error)
      });
    }
  }
);
