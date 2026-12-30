// Run the packed display scripts and hit testing in Node, without live matchmaking.
// Usage: node V3/test.cjs <preview directory> pc|phone [10|20]
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const canvas = require('@napi-rs/canvas');
const { xml2js } = require('xml-js');

const [, , folder, target] = process.argv;
assert(folder && ['pc', 'phone'].includes(target));
const lib = path.resolve(folder, 'mobile/play');
const here = target === 'pc' ? path.resolve(folder, 'pc') : lib;
const read = file => fs.readFileSync(path.join(here, file), 'utf8');
assert.match(read('index.html'), /skirmish\.js[^>]*><\/script>\s*<script src="main\.js/);
assert.match(read('main.js'), /P\.flush\(\);P\.installSkirmish\(P\.root\)/);
assert.match(fs.readFileSync(path.join(lib, 'sw.js'), 'utf8'), /'skirmish.js'/);

class DOMParser {
    parseFromString(text) {
        function element(e) {
            return {
                nodeType: e.type === 'element' ? 1 : 3, nodeName: e.name, nodeValue: e.text,
                childNodes: (e.elements || []).map(element),
                attributes: Object.entries(e.attributes || {}).map(([name, value]) => ({ name, value }))
            };
        }
        return element(xml2js(text));
    }
}
const storage = new Map();
Object.assign(global, {
    window: global, DOMParser, Path2D: canvas.Path2D, DOMMatrix: canvas.DOMMatrix,
    document: { createElement: () => canvas.createCanvas(1, 1) },
    localStorage: { getItem: k => storage.get(k), setItem: (k, v) => storage.set(k, v) }
});
for (const file of ['player', 'script', 'stage', 'sets', 'skirmish']) require(path.join(lib, file + '.js'));
const P = window.Player;
const bytes = fs.readFileSync(path.join(here, 'game.bin'));
P.boot(bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength));
const r = P.root;
P.C = canvas.createCanvas(...P.size).getContext('2d');
P.view = [1, 0, 0, 1, 0, 0];
// Expose the normal three-button layout without opening a connection.
P.host.ccNet = cmd => cmd === 'can' ? 1 : '';

function advance(until, message) {
    for (let i = 0; i < 1000 && !until(); ++i) P.frame();
    assert(until(), message);
    assert.deepEqual(P.errors, []);
}
function tap(x, y) {
    P.pointer('move', x, y);
    P.pointer('down', x, y);
    P.frame();
    P.pointer('up', x, y);
    P.frame();
}
function press(label) {
    const button = r.ccL.$c.find(clip => clip.message === label && clip.onRelease);
    assert(button, 'Missing button ' + label);
    tap(button._x + 95, button._y + 26);
}
function mission(n) {
    P.calls.cc('play', n);
    advance(() => r.ccMode === 'battle' && r.panel.game.level.level === n, 'Mission ' + n);
    // Skip the fight, then let the game itself run the victory sequence.
    r.panel.game.level.win();
    advance(() => r.ccScreen === 'debrief', 'Mission debrief');
    press('CONTINUE');
}

async function run() {
    const { resolveObjectURL } = require('node:buffer');
    for (const sheet of new Set(P.pics.filter(Boolean).map(pic => pic.s))) {
        if (!sheet.url) continue;
        const data = await resolveObjectURL(sheet.url).arrayBuffer();
        sheet.img = await canvas.loadImage(Buffer.from(data));
        sheet.ok = true;
    }
    P.frame();
    r.gotoAndPlay(r._totalframes);
    P.flush();
    P.installSkirmish(r);
    for (let i = 0; !r.panel && i < 100; i++) await new Promise(ok => setTimeout(ok, 20));
    advance(() => r.ccMode === 'splash', 'Title');
    const n = Number(process.argv[4] || (target === 'pc' ? 10 : 20));
    assert(n === 10 || n === 20);
    const side = n === 10 ? 'good' : 'evil';
    mission(n - 1);
    assert.notEqual(r.ccScreen, 'campaignEnd');
    advance(() => r.ccMode === 'battle' && r.panel.game.level.level === n, 'Next mission');
    r.panel.game.level.win();
    advance(() => r.ccScreen === 'debrief', 'Final debrief');
    press('CONTINUE');
    assert.equal(r.ccScreen, 'campaignEnd');
    for (let i = 0; i < 70; i++) P.frame();
    P.draw();
    tap(P.size[0] / 2, 372); // original PLAY AGAIN button
    advance(() => r.ccMode === 'splash' && !r.ccScreen, 'Play Again');
    mission(n);
    assert.equal(r.ccScreen, 'campaignEnd');
    assert.equal(r.panel.state, 'gameComplete');
    assert.equal(r.CC.scores.length, 2);
    assert(r.CC.medal['m' + n]);
    press('SKIRMISH');
    assert.equal(r.ccScreen, 'skirmish');
    assert.equal(r.ccSk.side, side);
    for (let i = 1; i < 5; ++i) press('MAP: ' + i + ' OF 5');
    assert.equal(r.ccSk.map, 4);
    assert.equal(r.ccSkT[1].message, 'TWIN RIDGES');
    P.draw();
    press('START');
    advance(() => r.ccMode === 'battle', 'Start Twin Ridges');
    const L = r.panel.game.level;
    assert.equal(L.level, 45);
    assert.equal(r.panel.game.team, side);
    assert(r.ccBig && L.ccSkirmish);
    assert.deepEqual([L.arena.cols, L.arena.rows], [40, 40]);
    assert.deepEqual([L.cash, L.cashOppo], [5000, 5000]);
    for (const team of ['good', 'evil']) {
        assert(L.units.some(u => u.type === 'UH_' + team));
        assert(L.units.some(u => u.type === 'UD_' + team));
        assert(L.buildings.some(b => b.type === 'BA_' + team));
    }
    P.draw();
    assert.equal(r.CC.scores.length, 2);
    assert(storage.has('v3-cac:legocrystalien'));
    assert(!storage.has('cac:legocrystalien'));
    assert.deepEqual(P.errors, []);
    console.log(target, side, P.rules, 'passed');
}
run().then(() => process.exit(0), e => { console.error(e); process.exit(1); });
