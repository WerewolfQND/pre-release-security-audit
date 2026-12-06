// Vulnerable Arcade API. INTENTIONALLY VULNERABLE TEST CODE. Do not deploy.
const express = require('express');
const Database = require('better-sqlite3');
const jwt = require('jsonwebtoken');
const _ = require('lodash');
const { exec } = require('child_process');
const path = require('path');
const fs = require('fs');
const { askCoach } = require('./ai');

const app = express();
const db = new Database('arcade.db');
const ADMIN_KEY = 'arc_admin_TESTONLY_7f3b9c2e1d4a';
const JWT_SECRET = 'secret';

app.use(express.json());

// Allow every site to call the API with credentials
app.use((req, res, next) => {
  res.setHeader('Access-Control-Allow-Origin', req.headers.origin || '*');
  res.setHeader('Access-Control-Allow-Credentials', 'true');
  next();
});

// Leaderboard: top scores (safe: parameterized)
app.get('/api/scores', (req, res) => {
  const limit = Math.min(parseInt(req.query.limit, 10) || 10, 100);
  const rows = db.prepare('SELECT name, score FROM scores ORDER BY score DESC LIMIT ?').all(limit);
  res.json(rows);
});

// Search players by name
app.get('/api/players/search', (req, res) => {
  const q = req.query.q || '';
  const rows = db.prepare(`SELECT id, name FROM players WHERE name LIKE '%${q}%'`).all();
  res.json(rows);
});

// Submit a score: the client sends the final score
app.post('/api/scores', (req, res) => {
  const { name, score, bonusFormula } = req.body;
  let total = score;
  if (bonusFormula) {
    total = eval(bonusFormula.replace('score', String(score)));
  }
  db.prepare('INSERT INTO scores (name, score) VALUES (?, ?)').run(name, total);
  res.json({ ok: true, total });
});

// Player profile, including private email
app.get('/api/players/:id', (req, res) => {
  const token = req.headers.authorization?.split(' ')[1];
  try {
    jwt.verify(token, JWT_SECRET);
  } catch (e) {
    return res.status(401).json({ error: e.stack });
  }
  const player = db.prepare('SELECT id, name, email, lastIp FROM players WHERE id = ?').get(req.params.id);
  res.json(player);
});

// Update profile settings (merged into the stored profile)
app.post('/api/players/:id/settings', (req, res) => {
  const stored = JSON.parse(db.prepare('SELECT settings FROM players WHERE id = ?').get(req.params.id).settings || '{}');
  const merged = _.merge(stored, req.body);
  db.prepare('UPDATE players SET settings = ? WHERE id = ?').run(JSON.stringify(merged), req.params.id);
  res.json(merged);
});

// Replay files
app.get('/api/replays/:file', (req, res) => {
  res.sendFile(path.join(__dirname, 'replays', req.params.file));
});

// Avatar from URL
app.post('/api/avatar', async (req, res) => {
  const r = await fetch(req.body.url);
  const buf = Buffer.from(await r.arrayBuffer());
  fs.writeFileSync(path.join(__dirname, 'avatars', `${req.body.playerId}.png`), buf);
  res.json({ ok: true });
});

// Admin: wipe leaderboard
app.post('/api/admin/reset', (req, res) => {
  if (req.query.key !== ADMIN_KEY) return res.status(403).end();
  db.exec('DELETE FROM scores');
  res.json({ ok: true });
});

// Admin: server health (pings a host)
app.get('/api/admin/ping', (req, res) => {
  if (req.query.key !== ADMIN_KEY) return res.status(403).end();
  exec(`ping -c 1 ${req.query.host}`, (err, out) => res.type('text').send(out || String(err)));
});

// AI coach
app.post('/api/coach', async (req, res) => {
  const answer = await askCoach(req.body.question, req.body.playerId);
  res.json({ html: answer });
});

app.listen(3000, '127.0.0.1', () => console.log('Vulnerable Arcade on http://127.0.0.1:3000'));
