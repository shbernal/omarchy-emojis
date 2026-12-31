function normalizedQuery(query) {
  var raw = String(query || "").trim().toLowerCase()
  return raw.normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "").replace(/[\s:(),!?.\u2010-\u2015-]+/g, " ").trim() || raw
}

function parseEmojis(raw) {
  try {
    var data = JSON.parse(String(raw || ""))
    if (!Array.isArray(data)) return []
    return data.filter(function(item) { return item && item.e }).map(function(item) {
      var en = normalizedQuery(item.name)
      var es = normalizedQuery(item.es)
      var text = normalizedQuery([en, es].concat(item.keywords || []).join(" "))
      return { e: item.e, en: en, es: es, names: " " + en + " " + es + " ",
               text: text, words: text.split(" ") }
    })
  } catch (e) {
    return []
  }
}

// One insertion, deletion, substitution or adjacent transposition.
function nearWord(a, b) {
  if (Math.abs(a.length - b.length) > 1) return false
  var i = 0
  while (i < a.length && a[i] === b[i]) i++
  if (a.length > b.length) return a.slice(i + 1) === b.slice(i)
  if (a.length < b.length) return a.slice(i) === b.slice(i + 1)
  return a.slice(i + 1) === b.slice(i + 1) ||
    (a[i] === b[i + 1] && a[i + 1] === b[i] && a.slice(i + 2) === b.slice(i + 2))
}

function matchRank(item, query, terms) {
  if (item.en === query || item.es === query) return 0
  if (item.en.indexOf(query) === 0 || item.es.indexOf(query) === 0) return 1
  var rank = 2
  for (var i = 0; i < terms.length; i++) {
    var term = terms[i]
    var whole = " " + term + " "
    if (item.names.indexOf(whole) >= 0) continue
    if (item.words.indexOf(term) >= 0) rank = Math.max(rank, 3)
    else if (item.text.indexOf(term) >= 0) rank = Math.max(rank, 4)
    else {
      if (term.length < 4) return -1
      var j = 0
      while (j < item.words.length && !nearWord(term, item.words[j])) j++
      if (j === item.words.length) return -1
      rank = 5
    }
  }
  // A typo in the full name beats the same typo in a related keyword.
  if (rank === 5 && !nearWord(query, item.en) && !nearWord(query, item.es)) return 6
  return rank
}

function filterEmojis(emojis, query, limit, recents) {
  var values = Array.isArray(emojis) ? emojis : []
  var needle = normalizedQuery(query)
  var max = limit == null || isNaN(limit) ? values.length : Math.max(0, Number(limit))
  if (!needle || !max) return values.slice(0, max)
  var terms = needle.split(" ")
  var history = recents || []
  var hits = []
  for (var i = 0; i < values.length; i++) {
    var item = values[i]
    var rank = matchRank(item, needle, terms)
    if (rank < 0) continue
    var recent = history.indexOf(item.e)
    hits.push({ index: i, rank: rank, recent: recent < 0 ? history.length : recent })
  }
  hits.sort(function(a, b) {
    return a.rank - b.rank || a.recent - b.recent || a.index - b.index
  })
  return hits.slice(0, max).map(function(hit) { return values[hit.index] })
}

if (typeof module !== "undefined") {
  module.exports = { parseEmojis: parseEmojis, normalizedQuery: normalizedQuery, filterEmojis: filterEmojis }
}
