const REASONS = ['offensive', 'dangerous', 'incorrect', 'other'];
const MAX_ANSWER_LENGTH = 2000;

function parseReport(req) {
  let body;
  try {
    body = typeof req.body === 'string' ? JSON.parse(req.body) : req.body;
  } catch {
    return null;
  }
  const answer = typeof body?.answer === 'string' ? body.answer.trim() : '';
  if (!answer || !REASONS.includes(body.reason)) {
    return null;
  }
  return { answer: answer.slice(0, MAX_ANSWER_LENGTH), reason: body.reason };
}

module.exports = async (req, res) => {
  if (req.method !== 'POST') {
    res.setHeader('Allow', 'POST');
    return res.status(405).end();
  }
  const report = parseReport(req);
  if (!report) {
    return res.status(400).end();
  }
  const webhookUrl = process.env.REPORT_WEBHOOK_URL;
  if (!webhookUrl) {
    return res.status(503).end();
  }
  try {
    const response = await fetch(webhookUrl, {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({
        allowed_mentions: { parse: [] },
        embeds: [
          { title: `Reported answer: ${report.reason}`, description: report.answer },
        ],
      }),
      signal: AbortSignal.timeout(8000),
    });
    return res.status(response.ok ? 204 : 502).end();
  } catch {
    return res.status(502).end();
  }
};
