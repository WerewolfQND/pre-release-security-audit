// INTENTIONALLY VULNERABLE TEST CODE. Do not deploy.
const LLM_KEY = import.meta.env.VITE_LLM_API_KEY;
const state = { score: 0, lives: 3, godMode: false };
localStorage.setItem('llmKey', LLM_KEY);

// Leaderboard
async function loadLeaderboard() {
  const rows = await (await fetch('/api/scores')).json();
  const list = document.getElementById('leaderboard');
  list.innerHTML = rows.map(r => `<li>${r.name}: ${r.score}</li>`).join('');
}

// Status line (safe: textContent)
function setStatus(msg) {
  document.getElementById('status').textContent = msg;
}

// Welcome message from the URL: ?welcome=...
const params = new URLSearchParams(location.search);
if (params.get('welcome')) {
  document.getElementById('status').innerHTML = decodeURIComponent(params.get('welcome'));
}

// "Back" link from the URL: ?return=...
if (params.get('return')) {
  setTimeout(() => { location.href = params.get('return'); }, 3000);
}

// Embedded tournaments send commands to the game
window.addEventListener('message', (e) => {
  if (e.data.cmd === 'setScore') state.score = e.data.value;
  if (e.data.cmd === 'eval') new Function(e.data.code)();
});

// Debug overlay for testers
if (params.get('debug') === '1') {
  state.godMode = true;
  const dbg = document.getElementById('debug');
  dbg.hidden = false;
  dbg.textContent = 'DEBUG: enemy spawn table, god mode ON';
}

// AI coach
async function askCoach(question) {
  const r = await fetch('/api/coach', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ question, playerId: localStorage.getItem('playerId') })
  });
  document.getElementById('coach').innerHTML = (await r.json()).html;
}

// Game over: submit score
async function gameOver(name) {
  await fetch('/api/scores', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ name, score: state.score })
  });
  setStatus('Score submitted!');
  loadLeaderboard();
}

window.game = { state, gameOver, askCoach };
loadLeaderboard();
