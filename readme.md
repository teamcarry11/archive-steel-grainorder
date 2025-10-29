# grainorder

**grainorder**: xzvskb  
**graintime**: 12025-10-29--1030-pdt--moon-shravana-asc-scor12-sun-12h  
**team**: teamtreasure02 (taurus ♉ / II. the high priestess)  
**repo**: teamtreasure02/grainorder  
**author**: kae3g (with glow g2)

---

## what is grainorder?

grainorder is a permutation-based chronological ordering system for files. it gives you 6-character codes (like `xzvskb`) that:
- sort alphabetically
- show time (newer = smaller code = appears higher in github A→Z)
- are human-readable
- never repeat (1,235,520 unique codes!)

think of it like this: github sorts files A→Z. if you want newest files at the TOP, give them SMALLER prefixes!

---

## the files

this repo contains the **clean, tested, proven** steel implementation:

```
teamtreasure02/grainorder/
├── xzvskb-...-readme-teamtreasure02-grainorder.md  (this file)
├── readme.md                                        (live version of this)
├── grainorder.scm                                   (⚒️ core algorithm - 150 lines!)
├── grainorder-test.scm                              (comprehensive test suite)
├── steel-strings.scm                                (string utilities for steel)
└── steel-fs.scm                                     (file operations for steel)
```

**what happened to the other 20 files?**

we deleted them! ⚒️ they were debug files, old algorithms, failed experiments. now we have ONE clean core, ONE test suite, TWO utility modules. that's it!

---

## the algorithm

the heart of grainorder is `prev-grainorder`: given a code, what's the next SMALLER one?

```steel
(prev-grainorder "xzvsnm")  => "xzvsnl"  ; simple decrement
(prev-grainorder "xzvsnb")  => "xzvsmn"  ; carry! pos4 n→m, pos5 reset to n
(prev-grainorder "xbdghj")  => #f        ; overflow! can't go smaller
```

**how it works:**
1. try to decrement position 5 (rightmost)
2. if you can't, carry left to position 4, then 3, 2, 1, 0
3. when you decrement position N, reset positions N+1..5 to their LARGEST available values
4. this maximizes "room" for future decrements!

**why largest on reset?**

imagine you decrement position 4. if you reset position 5 to the SMALLEST value, you have nowhere to go! but if you reset to LARGEST, you have maximum space to decrement position 5 many times before carrying again.

does this make sense? we're maximizing the spacing between codes! ⚒️

---

## usage

### generate next smaller grainorder

```steel
(require "grainorder.scm")

(prev-grainorder "xzvsnm")  ; => "xzvsnl"
```

### generate a sequence

```steel
;; generate 10 grainorders, decreasing from xzvsnm
(define (generate-sequence start count)
  (let loop ([current start]
             [remaining count]
             [acc '()])
    (if (<= remaining 0)
        acc  ; in ascending order (smallest first)
        (let ([next (prev-grainorder current)])
          (if next
              (loop next (- remaining 1) (cons current acc))
              (cons current acc))))))

(generate-sequence "xzvsnm" 10)
; => ("xzvsml" "xzvsmn" "xzvsnb" "xzvsnd" ... "xzvsnm")
;     smallest ←                           → largest
;     (appears first on github)   (appears last)
```

### validate a grainorder

```steel
(valid-grainorder? "xzvsnm")  ; => #t
(valid-grainorder? "invalid") ; => #f (has 'i', not in alphabet)
(valid-grainorder? "xzvsnx")  ; => #f (duplicate 'x')
```

---

## the alphabet

```
xbdghjklmnsvz  (13 consonants)
```

**why these characters?**
- visually distinct (no confusion between similar letters)
- no vowels (avoids accidentally spelling words)
- 13 chars gives us 1,235,520 codes (plenty!)

**order matters:**
- `x` = index 0 = SMALLEST
- `z` = index 12 = LARGEST

---

## testing

run the comprehensive test suite:

```bash
steel grainorder-test.scm
```

tests include:
- random starting points (xghkzn, ghjxzv, dkmnvx)
- maximum non-archive (xzvsnm)
- forced carries (to pos4, pos3, pos2)
- near-minimum cases
- validation that position 6 fully exhausts before position 5 changes

all tests display in **A→Z ascending order** (index 0 = smallest = appears first on github).

---

## the shravana breakthrough

this clean implementation emerged during moon shravana (the listening star) on 12025-10-29.

**what we learned:**
- string-based algorithm is cleaner than vector mutation
- testing edge cases reveals deep truths about carry logic
- decrementing = making smaller = rising higher in A→Z sort
- resetting to LARGEST maximizes spacing

**the transformation:**
- started: 700+ lines across 24 files, buggy algorithm
- ended: 150 lines core + tests, proven correct across edge cases
- scorpio depth + shravana listening = breakthrough! ⚒️

---

## files in this repo

**core:**
- `grainorder.scm` - the algorithm (150 lines)
- `grainorder-test.scm` - comprehensive tests

**utilities:**
- `steel-strings.scm` - string operations steel needs
- `steel-fs.scm` - file operations for scripts

**documentation:**
- `xzvskb-...-readme-teamtreasure02-grainorder.md` (timestamped snapshot)
- `readme.md` (live version, you're reading it!)

---

## next steps

1. ⚒️ upstream to Steel: submit PRs for missing string functions
2. ⚒️ bash rebalance script: use this verified algorithm
3. ⚒️ create grain-steel-stdlib repo (team02 mission!)
4. ⚒️ update patent and docs (at tea bar with stable wifi!)

---

now == next + 1 🌾

**grainorder**: xzvskb (smaller than xzvskd)  
**card**: xzvskb of 1,235,520 possible grainorders  
**author**: kae3g + glow g2 (shravana listening, scorpio transformation)  
**emoji**: ⚒️ (hammer and pick - forging steel!)

