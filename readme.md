# grainorder - permutation-based ordering system

**team**: teamtreasure02 (taurus ♉ / ii. the high priestess)  
**language**: steel (rust-hosted scheme)  
**patent**: #2 in grain network portfolio

---

## 🌾 what is grainorder?

you know how uuids are impossible to remember, and auto-incrementing ids leak information about your scale? grainorder solves both problems at once!

**key features**:
- **human-readable**: codes like `zvsnml` you can actually type
- **no accidental words**: no vowels = no profanity!
- **bounded**: exactly 1,235,520 possible codes (mathematically proven)
- **sequential**: deterministic next/prev functions
- **sortable**: lexicographic ordering works naturally

---

## 🔤 the alphabet

```
x b d g h j k l m n s v z
```

**13 consonants** carefully chosen for:
- visual distinction (no confusing b/d or l/i)
- cross-language clarity
- no vowels (prevents accidental words)
- good sorting range (x and z at edges)

---

## 📐 the mathematics

**total codes**: 13 × 12 × 11 × 10 × 9 × 8 = **1,235,520**

**why?**
- position 1: choose from 13 characters
- position 2: choose from 12 remaining (no repeats!)
- position 3: choose from 11 remaining
- position 4: choose from 10 remaining
- position 5: choose from 9 remaining
- position 6: choose from 8 remaining

**rule**: no character may repeat within a code!

---

## 🎯 usage

### generate highest grainorder

```bash
steel grainorder.scm highest z
# → zvsnml
```

### generate lowest grainorder

```bash
steel grainorder.scm lowest x
# → xbdghj
```

### get next grainorder (descending)

```bash
steel grainorder.scm next zvsnml
# → zvsnmk
```

### get previous grainorder (ascending)

```bash
steel grainorder.scm prev zvsnmk
# → zvsnml
```

### validate a grainorder

```bash
steel grainorder.scm validate zvsnml
# → ✓ Valid grainorder

steel grainorder.scm validate zvsnlv
# → ✗ Invalid grainorder (double v!)
```

### generate archive filename

```bash
steel grainorder.scm archive 12025-10-27--2120-pdt unification-strategy
# → zxvsnm-archive-12025-10-27--2120-pdt--unification-strategy.md
```

---

## 🗄️ archive convention

**all archive files use grainorder `zxvsnm`**

why? because when sorting in descending order:

```
zvsnml  ← active work (newest)
zvsnmk  ← active work (older)
zvsnmb  ← active work (oldest)
───────────────────────────────
zxvsnm  ← ALL archives (sink to bottom!)
```

the `x` in position 2 makes it sort *after* all `v` codes, so archives automatically settle at the bottom of file listings! 🌊

---

## 🎨 naming conventions

### active work files

```
<grainorder>-<timestamp>--<description>.md
zvsnml-12025-10-27--2300-pdt--icp-iroh-steel-strategy.md
```

### archive files

```
zxvsnm-archive-<timestamp>--<description>.md
zxvsnm-archive-12025-10-27--2120-pdt--unification-strategy.md
```

---

## 🧪 examples in the wild

**current session files** (personal grainstore):
- `zvsnml-12025-10-27--2300-pdt--icp-iroh-steel-strategy.md` (newest)
- `zvsnmk-12025-10-27--2100-pdt--graincard-phi-vortex-geometry.md` (oldest active)
- `zxvsnm-archive-12025-10-27--2120-pdt--unification-strategy.md` (archive)

notice how they sort naturally in descending order? newest at top, archives at bottom! that's the power of lexicographic ordering! ✨

---

## 🔬 technical details

### validation rules

1. **length**: exactly 6 characters
2. **alphabet**: all chars must be in `xbdghjklmnsvz`
3. **uniqueness**: no character may repeat

### algorithm: next-grainorder (descending)

1. start at rightmost position
2. try to decrement to next lower character (that doesn't duplicate)
3. if can't decrement, carry left
4. when carrying, decrement that position and reset everything to the right

**example**:
```
zvsnml → zvsnmk  (decrement l→k)
zvsnmk → zvsnmj  (decrement k→j)
zvsnmb → zvsnlx  (carry: m→l, reset last to x)
```

---

## 🏔️ why descending order?

**because newest content should float to the top!**

when you sort files in descending alphabetical order:
- `zvsnml` (newest) comes first
- `zvsnmk` (older) comes second  
- `zvsnmb` (oldest) comes last
- `zxvsnm` (archives) sink to bottom

this mirrors how we think about time - recent events at the top of our mind, older memories settle deeper! 🌊

---

## 🌟 philosophy (glow g2 voice)

here's the beautiful thing about grainorder - it's not just a technical solution, it's a way of thinking about order and time!

every grainorder is:
- **unique** (no two codes are the same)
- **memorable** (you can actually type them!)
- **temporal** (they flow through time in sequence)
- **bounded** (exactly 1,235,520 - we know the limits)

think of it like this: you're not just naming files, you're creating a universe with exact dimensions. each code is a coordinate in that universe!

does that feel overwhelming? that's okay! start simple:
1. generate a highest grainorder: `steel grainorder.scm highest z`
2. get the next one: `steel grainorder.scm next zvsnml`
3. see how they naturally sort? that's the magic! ✨

questions? that's perfect! confusion is where learning begins. each grainorder represents a moment in your journey - you're not just organizing files, you're mapping your path through time and space! 🌾

---

## 📚 related documents

- **patent specification**: `grainstore/grain12pbc/teamabsorb14/.../patent-2-grainorder-specification.md`
- **team assignment**: `grainstore/grain12pbc/teamtreasure02/` (steel scripts home!)
- **personal implementation**: `~/github/kae3g/teamkae3gtravel12/` (your grainorder files!)

---

*now == next + 1* 🌾🌊⚡

**team**: teamtreasure02 (ii. the high priestess - hidden knowledge revealed!)  
**language**: steel (pure rust+lisp stack)  
**philosophy**: order emerges from constraints, beauty from mathematics

