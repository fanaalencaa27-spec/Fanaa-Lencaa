require('dotenv').config();
const express = require('express');
const cors = require('cors');
const jwt = require('jsonwebtoken');

const app = express();
app.use(cors({ origin: process.env.CORS_ORIGIN || '*' }));
app.use(express.json());

const JWT_SECRET = process.env.JWT_SECRET || 'betx-demo-secret-change-me';
const demoUser = { id: 1, username: 'demo', full_name: 'BetX Player', role: 'PLAYER', balance: 5000 };
const bets = [];

const matches = [
  { id: 101, sport: 'Football', league: 'Premier League', home: 'Manchester City', away: 'Arsenal', time: 'Today 8:30 PM', live: false, odds: { home: 2.10, draw: 3.25, away: 3.40 } },
  { id: 102, sport: 'Football', league: 'La Liga', home: 'Real Madrid', away: 'Barcelona', time: 'Today 10:00 PM', live: true, score: '1 - 0', odds: { home: 1.85, draw: 3.60, away: 4.20 } },
  { id: 103, sport: 'Basketball', league: 'NBA', home: 'Boston Celtics', away: 'Miami Heat', time: 'Tomorrow 1:00 AM', live: false, odds: { home: 1.65, away: 2.25 } },
  { id: 104, sport: 'Football', league: 'CAF Champions League', home: 'Al Ahly', away: 'Esperance', time: 'Tomorrow 7:00 PM', live: false, odds: { home: 1.72, draw: 3.40, away: 4.50 } },
];

function auth(req, res, next) {
  const token = (req.headers.authorization || '').replace(/^Bearer\s+/i, '');
  if (!token) return res.status(401).json({ message: 'Authentication required' });
  try { req.user = jwt.verify(token, JWT_SECRET); next(); }
  catch { return res.status(401).json({ message: 'Invalid or expired token' }); }
}

app.get('/api/health', (_, res) => res.json({ ok: true, service: 'betx-et-backend', mode: 'demo' }));

app.post('/api/auth/login', (req, res) => {
  const { username, password } = req.body;
  if (!username || !password) return res.status(400).json({ message: 'Username and password are required' });
  if (password !== 'demo123') return res.status(401).json({ message: 'Invalid demo credentials' });
  const token = jwt.sign({ id: demoUser.id, username: username.trim() || demoUser.username, role: demoUser.role }, JWT_SECRET, { expiresIn: '8h' });
  res.json({ token, user: { ...demoUser, username: username.trim() || demoUser.username } });
});

app.post('/api/auth/register', (req, res) => {
  const username = String(req.body.username || '').trim();
  if (!username) return res.status(400).json({ message: 'Username is required' });
  const token = jwt.sign({ id: demoUser.id, username, role: demoUser.role }, JWT_SECRET, { expiresIn: '8h' });
  res.status(201).json({ token, user: { ...demoUser, username } });
});

app.get('/api/matches', (req, res) => {
  const sport = String(req.query.sport || 'All');
  const filtered = sport === 'All' ? matches : matches.filter((match) => match.sport === sport);
  res.json({ matches: filtered });
});

app.get('/api/profile', auth, (_, res) => res.json({ user: demoUser }));

app.get('/api/bets', auth, (_, res) => res.json({ bets }));

app.post('/api/bets', auth, (req, res) => {
  const selection = req.body.selection;
  const stake = Number(req.body.stake);
  if (!selection || !Number.isFinite(stake) || stake < 1) return res.status(400).json({ message: 'Select an outcome and enter a valid demo stake' });
  if (stake > demoUser.balance) return res.status(400).json({ message: 'Insufficient demo balance' });
  const bet = { id: Date.now(), selection, stake, odds: Number(req.body.odds), status: 'PENDING', createdAt: new Date().toISOString() };
  demoUser.balance -= stake;
  bets.unshift(bet);
  res.status(201).json({ bet, balance: demoUser.balance });
});

app.post('/api/wallet/reset', auth, (_, res) => {
  demoUser.balance = 5000;
  res.json({ balance: demoUser.balance });
});

app.use((err, _, res, next) => {
  console.error(err);
  if (res.headersSent) return next(err);
  res.status(500).json({ message: 'Server error' });
});

const port = Number(process.env.PORT || 3000);
app.listen(port, () => console.log(`BetX Ethiopia demo API running at http://0.0.0.0:${port}`));
