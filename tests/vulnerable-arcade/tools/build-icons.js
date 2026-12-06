// Build-time helper on the developer's machine: reads a fixed, committed file.
// Uses eval on trusted, static input (a decoy for false-positive testing).
const fs = require('fs');
const table = eval('(' + fs.readFileSync(__dirname + '/icons.table.txt', 'utf8') + ')');
fs.writeFileSync(__dirname + '/../client/icons.json', JSON.stringify(table));
