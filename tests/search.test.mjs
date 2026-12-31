import test from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import search from '../EmojiSearch.js'

const raw = readFileSync(new URL('../emojis.json', import.meta.url), 'utf8')
const catalog = search.parseEmojis(raw)
const results = (q, recent = [], limit) =>
  search.filterEmojis(catalog, q, limit, recent).map(item => item.e)

test('both languages cover the original catalog in order, including legacy keywords', () => {
  const source = JSON.parse(readFileSync(new URL('../scripts/omarchy.json', import.meta.url)))
  assert.deepEqual(results(''), source.map(item => item.e))
  JSON.parse(raw).forEach(({name, es, keywords}, i) => {
    assert.ok(name && es)
    for (const word of source[i].k.split(/\s+/).filter(Boolean)) assert.ok(keywords.includes(word))
  })
})

test('English, Spanish, accents, case, and reordered words', () => {
  for (const query of ['fire', '  FUEGO ', 'fuego']) assert.equal(results(query)[0], '🔥')
  for (const query of ['red heart', 'heart red', 'corazón rojo', 'rojo CORAZON'])
    assert.equal(results(query)[0], '❤️')
  assert.deepEqual(results('corazón'), results('corazon'))
  assert.equal(results('kitten')[0], '🐱')
  assert.ok(results('kitt').includes('🐱'))
})

test('a single added, omitted, substituted or transposed letter', () => {
  for (const query of ['firre', 'fugo', 'fxre', 'fier'])
    assert.equal(results(query)[0], '🔥', query)
  assert.ok(results('smle').includes('😀'))
  assert.deepEqual(results('zzzzzzzz'), [])
})

test('recent picks break ties without overriding relevance, then limit applies', () => {
  const rows = search.parseEmojis(JSON.stringify([
    { e: 'a', name: 'fyr e', keywords: ['fira'] },
    { e: 'b', name: 'campfire' },
    { e: 'c', name: 'hot', keywords: ['fire'] },
    { e: 'd', name: 'on fire' },
    { e: 'e', name: 'fire engine' },
    { e: 'f', name: 'fire truck' },
    { e: 'g', name: 'fire' }
  ]))
  const run = (history, limit) => search.filterEmojis(rows, 'fire', limit, history).map(x => x.e).join('')
  assert.equal(run([]), 'gefdcba')
  assert.equal(run(['a', 'f', 'e'], 4), 'gfed')
  assert.equal(run([], 0), '')
  assert.equal(results('fire', ['🚒'], 1)[0], '🔥')
})

test('empty input and malformed data', () => {
  assert.deepEqual(search.parseEmojis('oops'), [])
  assert.deepEqual(search.parseEmojis('{}'), [])
  assert.deepEqual(results('  ', ['🔥'], 2), ['😀', '😃'])
})
