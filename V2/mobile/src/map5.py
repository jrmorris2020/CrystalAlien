# Skirmish map 5, after a drawing of the owner's: two bases behind a ridge each, a pass at both ends of it, four pools of acid and
# crystals in the middle. Only the upper half is written down; the lower one is the same turned round, so both sides have the same
# ground. "#" rock, "~" acid, "*" crystals, "." open. A rock or a pool is at least two tiles wide, or no picture fits it.
import re, collections
HALF = [
    '##################....##################',
    '#############..............#############',
    '###########..................###########',
    '#########......................#########',
    '########....*................*..########',
    '#######....................*.....#######',
    '######........**........**........######',
    '#####.........**...................#####',
    '####....####.......**........###....####',
    '###.....#####......**.......####.....###',
    '###......#######################.....###',
    '##........####################........##',
    '##..........################..........##',
    '#......................................#',
    '#......~~~~~~~~.........~~~~~~~~~~.....#',
    '#......~~~~~~~~.........~~~~~~~~~~.....#',
    '#......~~~~~~~~.........~~~~~~~~~~.....#',
    '#......~~~~~~~~.........~~~~~~~~~~.....#',
    '........................................',
    '..................***...................',
]
ROWS = HALF + [r[::-1] for r in HALF[::-1]]
ROCK, ACID = set(range(1, 25)), set(range(29, 45))
AROUND = [(0, -1), (1, 0), (0, 1), (-1, 0), (1, -1), (1, 1), (-1, 1), (-1, -1)]


def letters(script):
    # the game's own letters for numbers, from its script with ascii2num
    a = re.search(r'new Array\((" ","!",.*?)\);', script).group(1)
    return [x.replace("\\'", "'").replace('\\"', '"').replace('\\\\', '\\') for x in re.findall(r'"((?:\\.|[^"\\])*)"', a)]


def text(data, script, rows=None):
    """The map as the game stores maps: this one, or the rows of another one (map4.py). Which picture goes
    where is learned from the original's maps: the one they use most often for a rock or a pool with the same kind of neighbours."""
    ROWS = rows or globals()['ROWS']
    asc = letters(script)
    num = {c: i for i, c in enumerate(asc)}
    seen = {}
    for s in re.findall(r'map\d+:"((?:\\.|[^"\\])*)"', data):
        s = s.replace("\\'", "'").replace('\\"', '"').replace('\\\\', '\\')
        cols, rows = num[s[0]], num[s[1]]
        ids = [num.get(c, 0) for c in s[2:2 + cols * rows]]
        for name, kind in ((1, ROCK), (2, ACID)):
            def is_in(x, y): return not (0 <= x < cols and 0 <= y < rows) or y * cols + x >= len(ids) or ids[y * cols + x] in kind
            for y in range(rows):
                for x in range(cols):
                    i = y * cols + x
                    if i < len(ids) and ids[i] in kind:
                        m = sum(1 << q for q, (dx, dy) in enumerate(AROUND) if is_in(x + dx, y + dy))
                        seen.setdefault((name, m), collections.Counter())[ids[i]] += 1

    def pick(name, m):
        if (name, m) in seen: return seen[name, m].most_common(1)[0][0]
        # nobody used that one: the closest there is, sides count more than corners
        def off(q): return sum((3 if i < 4 else 1) for i in range(8) if (q ^ m) >> i & 1)
        best = min((k for k in seen if k[0] == name), key=lambda k: (off(k[1]), -sum(seen[k].values())))
        return seen[best].most_common(1)[0][0]
    w, h = len(ROWS[0]), len(ROWS)
    assert all(len(r) == w for r in ROWS)
    out = asc[w] + asc[h]
    for y in range(h):
        for x in range(w):
            c = ROWS[y][x]
            if c in '#~':
                # beyond the edge of the map it is all rock
                m = sum(1 << q for q, (dx, dy) in enumerate(AROUND) if (ROWS[y + dy][x + dx] == c if 0 <= x + dx < w and 0 <= y + dy < h else c == '#'))
                out += asc[pick(1 if c == '#' else 2, m)]
            else: out += 'P' if c == '*' else ' '
    return out
