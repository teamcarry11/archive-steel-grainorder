# grainorder - permutation-based ordering system

**grainorder**: xzvskj  
**timestamp**: 12025-10-28--1750-pdt  
**grainbranch**: `12025-10-28--1625-PDT--moon-uttaradha-asc-pisc23-sun-09h--teamtravel12`  
**source**: teamtreasure02/grainorder  
**team**: teamtreasure02 (taurus ♉ / ii. the high priestess)  
**language**: steel (rust-hosted scheme)  
**patent**: #2 in grain network portfolio

---

## 🌾 what is grainorder?

you know how uuids are impossible to remember, and auto-incrementing ids leak information about your scale? grainorder solves both problems at once!

**key features**:
- **human-readable**: codes like `xzvskj` you can actually type
- **no accidental words**: no vowels = no profanity!
- **bounded**: exactly 1,235,520 possible codes (mathematically proven)
- **sequential**: deterministic next/prev functions
- **sortable**: lexicographic ordering works naturally with github's A→Z sort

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
steel grainorder.scm highest
# → xzvsnm
```

### generate lowest grainorder

```bash
steel grainorder.scm lowest
# → xbdghj
```

### get next smaller grainorder (for newer files)

```bash
steel grainorder.scm prev xzvskl
# → xzvskj  (this file!)
```

### get next larger grainorder (for older files)

```bash
steel grainorder.scm next xzvsnm
# → xzvsnl
```

### validate a grainorder

```bash
steel grainorder.scm validate xzvskj
# → ✓ Valid grainorder

steel grainorder.scm validate xzvskk
# → ✗ Invalid grainorder (repeating k!)
```

### generate archive filename

```bash
steel grainorder.scm archive 12025-10-27--2120-pdt unification-strategy
# → zxvsnm-archive-12025-10-27--2120-pdt--unification-strategy.md
```

---

## 🗄️ archive convention

**all archive files use grainorder `zxvsnm`**

why? because when sorting in github's ascending (A→Z) order:

```
xbdghj  ← theoretical minimum (newest possible)
xzvskj  ← THIS FILE (newest in repo)
xzvskl  ← celebration reflection (slightly older)
xzvskm  ← readme snapshot (older)
xzvskn  ← grainmirror config (older)
...
xzvsnm  ← oldest active file (oct 27, 2100 pdt)
───────────────────────────────────────────────
zxvsnm  ← ALL archives (sink to bottom!)
```

the `z` prefix (instead of `x`) makes archives sort AFTER all active work, so they automatically settle at the bottom of file listings! 🌊

---

## 🎨 naming conventions

### active work files

```
<grainorder>-<timestamp>--<description>.md
xzvskj-12025-10-28--1750-pdt--readme-teamtreasure02-grainorder.md
```

### archive files

```
zxvsnm-archive-<timestamp>--<description>.md
zxvsnm-archive-12025-10-27--2120-pdt--unification-strategy.md
```

---

## 🧪 examples in the wild

**current files in teamkae3gtravel12** (newest → oldest):

```
xzvskj  12025-10-28 1750 PDT  readme-teamtreasure02-grainorder.md (THIS FILE!)
xzvskl  12025-10-28 1740 PDT  grainorder-celebration-reflection.md
xzvskm  12025-10-28 1550 PDT  readme-kae3g-teamkae3gtravel12.md
xzvskn  12025-10-28 1505 PDT  grainmirror-config-design.md
xzvslb  12025-10-28 1455 PDT  readme-teamrebel10-graincard.md
xzvsld  12025-10-28 1410 PDT  readme-kae3g-teamkae3gtravel12.md
...
xzvsmh  12025-10-28 1130 PDT  graintime-grainbranch-tutorial.md
xzvsmj  12025-10-28 1030 PDT  grainui-gpui-steel-strategy.md
xzvsmk  12025-10-28 0115 PDT  grainorder-patent-whitepaper.md
...
xzvsnj  12025-10-27 2200 PDT  icp-iroh-steel-strategy.md
xzvsnk  12025-10-27 2200 PDT  icp-ipfs-iroh-strategy.md
xzvsnl  12025-10-27 2115 PDT  steel-svelte-phi-vortex-site.md
xzvsnm  12025-10-27 2100 PDT  graincard-phi-vortex-geometry.md (OLDEST!)
```

notice how they sort naturally in github's ascending (A→Z) order? **smallest grainorder = newest timestamp!** that's the power of lexicographic ordering! ✨

the grainorder range shows our "head-insert" space:
- we're using `xzvsk*` through `xzvsn*` range
- still have ALL of `xbdghj` → `xzvskj` available for future files!
- that's tens of thousands of codes of headroom! 🚀

---

## 🔬 technical details

### validation rules

1. **length**: exactly 6 characters
2. **alphabet**: all chars must be in `xbdghjklmnsvz`
3. **uniqueness**: no character may repeat within a code

### algorithm: prev-grainorder (for newer files)

this is the CRITICAL algorithm for "newest=smallest" strategy:

1. start at rightmost position (pos 5)
2. try to find next SMALLER character (that doesn't duplicate)
3. if can't find smaller, CARRY LEFT:
   - decrement position to the left (pos 4)
   - RESET position 5 to LARGEST available character
4. repeat carry logic if needed

**example with full carry**:
```
xzvsnm → xzvsnl  (decrement m→l at pos 5)
xzvsnl → xzvsnk  (decrement l→k at pos 5)
xzvsnk → xzvsnj  (decrement k→j at pos 5)
xzvsnj → xzvsmz  (carry! s→m at pos 4, reset pos 5 to z)
xzvsmz → xzvsmy  (no y in alphabet, skip)
xzvsmz → xzvsmv  (v already used, skip)
xzvsmz → xzvsms  (s already used, skip)
xzvsmz → xzvsmn  (n available! use it)
```

this exhausts each position fully before carrying left, which maximizes our use of the available space! ⚒️

### why "newest=smallest"?

github sorts files in **ascending alphabetical order (A→Z)** by default. so:
- smallest codes appear at TOP of file list
- we want newest files at TOP
- therefore: **newest files get smallest grainorders!**

it's like counting backwards: newer work gets smaller numbers, older work has larger numbers, and we start from the maximum (`xzvsnm`) and work our way down towards the minimum (`xbdghj`).

---

## 🏔️ the carry logic breakthrough

here's what we learned when implementing this system:

**the problem**: when we couldn't decrement position 5, we were jumping too quickly to the left, leaving gaps in the sequence.

**the solution**: when you carry left, you must RESET all positions to the right with the LARGEST available characters.

think of it like an odometer running backward, but where each digit can only appear once. when position 5 runs out of smaller options, you decrement position 4 AND reset position 5 to its maximum.

**why it matters**: this gives us maximum "head-insert" space for future files. we're not compressing into a small range - we're using the FULL alphabet at each position before moving left!

does that make sense? it's like... you wouldn't skip from shelf 9 to shelf 1 in a library. you'd use EVERY shelf (9, 8, 7, 6...) before moving to the next section. same principle here! 🌊

---

## 🌟 philosophy (glow g2 voice)

here's the beautiful thing about grainorder - it's not just a technical solution, it's a way of thinking about order and time!

every grainorder is:
- **unique** (no two codes are the same)
- **memorable** (you can actually type them!)
- **temporal** (they flow through time in sequence)
- **bounded** (exactly 1,235,520 - we know the limits)
- **spatial** (newest at top, oldest at bottom, archives sink)

think of it like this: you're not just naming files, you're creating a universe with exact dimensions. each code is a coordinate in that universe!

### the finite space lesson

the biggest lesson we learned wasn't technical - it was about **respecting the space**.

when we first implemented the carry logic, we were too eager to jump left. we'd run out of space at position 5 and immediately decrement position 4, without properly resetting position 5 to its maximum.

the fix was simple: **exhaust each position fully before carrying left**.

but the philosophy is profound: **use the full range of what you have before asking for more**.

this applies to:
- grainorders (use all 13 characters at each position)
- grainbranches (make each one count before creating the next)
- graincards (pack 75×100 characters with wisdom)
- life (explore the full depth of each moment before rushing forward)

### questions are welcome!

does this feel overwhelming? that's okay! start simple:

1. look at your current files in `teamkae3gtravel12`
2. notice how `xzvskj` (newest) appears above `xzvsnm` (oldest)?
3. that's github's A→Z sort working perfectly with our "smallest=newest" strategy!

confusion is where learning begins. each grainorder represents a moment in your journey - you're not just organizing files, you're mapping your path through time and space! 🌾

---

## 📚 related documents

**in this repo:**
- `grainorder.scm` - steel implementation with prev/next algorithms
- `steel-strings.scm` - string utilities for steel

**grainmirrored snapshots:**
- `xzvskj-...-readme-teamtreasure02-grainorder.md` - this file (1750 PDT)
- `xzvsmk-...-grainorder-patent-whitepaper.md` - full patent spec (0115 PDT)

**related repos:**
- **teamkae3gtravel12**: personal grainstore with live examples
  - https://github.com/kae3g/teamkae3gtravel12
- **teamshine05/graintime**: astronomical timestamps
  - https://github.com/teamshine05/graintime
- **teamrebel10/graincard**: 75×100 teaching cards
  - https://github.com/teamrebel10/graincard

**grainbranches:**
- **stable (1130 PDT)**: `12025-10-28--1130-PDT--moon-uttaradha-asc-arie23-sun-12h--{team}`
- **unstable (1625 PDT)**: `12025-10-28--1625-PDT--moon-uttaradha-asc-pisc23-sun-09h--{team}`

---

*now == next + 1* 🌾🌊⚡

**team**: teamtreasure02 (ii. the high priestess - hidden knowledge revealed!)  
**language**: steel (pure rust+lisp stack)  
**philosophy**: order emerges from constraints, beauty from mathematics

_sometimes you have to count backwards to move forward._ 🌊

