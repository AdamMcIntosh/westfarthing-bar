const assert = require('node:assert/strict');
const test = require('node:test');
const fs = require('node:fs');
const path = require('node:path');
const m = require('../BarModel.js');

test('old and malformed preferences preserve default behavior', () => {
  for (const value of [undefined, null, [], '<img>', 1, { defaultCategory: 'bad', rightClick: 'exec', presets: ['30', -1, Infinity] }]) {
    assert.deepEqual(m.preferences(value), { favorites: [], hidden: [], defaultCategory: 'clipboard', rightClick: 'toggle', presets: [30, 60, 120] });
  }
});
test('favorites survive serialization in order, reject unknown IDs and cannot supply commands', () => {
  const p = m.preferences({ favorites: ['bulk-rename', 'color-picker', 'bulk-rename', '__proto__', '<img>', { id: 'awake', argv: ['bad'] }] });
  assert.deepEqual(m.favoriteTools(p).map(t => t.id), ['bulk-rename', 'color-picker']);
  assert.deepEqual(m.preferences(JSON.parse(JSON.stringify(p))), p);
  assert.deepEqual(m.favoriteTools(p)[0].argv, ['westfarthing', '--rename']);
});
test('pin, reorder, unpin, hide and show keep a consistent immutable list', () => {
  const initial = m.preferences({ favorites: ['bulk-rename', 'color-picker'] });
  const reordered = m.moveFavorite(initial, 'color-picker', -1);
  assert.deepEqual(reordered.favorites, ['color-picker', 'bulk-rename']);
  assert.deepEqual(initial.favorites, ['bulk-rename', 'color-picker']);
  assert.deepEqual(m.moveFavorite(initial, 'bulk-rename', -1), initial);
  const hidden = m.toggleHidden(reordered, 'color-picker');
  assert.deepEqual(hidden.favorites, ['bulk-rename']);
  assert(!m.visibleTools('clipboard', hidden).some(t => t.id === 'color-picker'));
  assert.deepEqual(m.toggleFavorite(hidden, 'color-picker'), hidden);
  const shown = m.toggleHidden(hidden, 'color-picker');
  assert(m.visibleTools('clipboard', shown).some(t => t.id === 'color-picker'));
  assert.deepEqual(m.toggleFavorite(shown, 'bulk-rename').favorites, []);
});
test('bounded presets and all valid actions/categories round trip', () => {
  for (const rightClick of ['toggle', 'popup', 'settings', 'none']) {
    for (const c of m.categories()) {
      const p = m.preferences({ defaultCategory: c.id, rightClick, presets: [1, 1440, 45] });
      assert.equal(p.defaultCategory, c.id);
      assert.equal(p.rightClick, rightClick);
      assert.deepEqual(p.presets, [1, 1440, 45]);
    }
  }
  assert.deepEqual(m.preferences({ presets: [0, 1441, 1.5] }).presets, [30, 60, 120]);
});
test('all translations and tools match and unsafe display text is neutralized', () => {
  const dir = path.join(__dirname, '../i18n');
  const en = JSON.parse(fs.readFileSync(path.join(dir, 'en.json')));
  for (const lang of ['da', 'ar']) assert.deepEqual(Object.keys(JSON.parse(fs.readFileSync(path.join(dir, lang + '.json')))).sort(), Object.keys(en).sort());
  for (const t of m.allTools()) assert.equal(typeof en[t.key], 'string');
  for (const s of ['<img src="https://invalid">', '<b>bad</b>\n\x01', '<'.repeat(300)]) {
    assert(!/[<>\n\x01]/.test(m.plain(s)));
    assert(m.plain(s).length <= 240);
  }
});

test('Qt array-like settings sequences restore favorites and presets', () => {
  const p = m.preferences({ favorites: { 0: 'bulk-rename', 1: 'color-picker', length: 2 }, presets: { 0: 15, 1: 45, 2: 90, length: 3 } });
  assert.deepEqual(p.favorites, ['bulk-rename', 'color-picker']);
  assert.deepEqual(p.presets, [15, 45, 90]);
});
