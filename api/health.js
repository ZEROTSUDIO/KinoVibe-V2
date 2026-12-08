export default function handler(req, res) {
  return res.status(200).json({
    status: 'ok',
    app: 'KinoVibe',
    version: '2.0.0-alpha.1',
    timestamp: new Date().toISOString()
  });
}
