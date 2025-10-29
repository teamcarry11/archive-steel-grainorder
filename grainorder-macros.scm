;; ╔══════════════════════════════════════════════════════════════════════════╗
;; ║                      GRAINORDER MACROS                                   ║
;; ║              kid-friendly 1-6 indexing (reversed, like place value!)     ║
;; ║                                                                          ║
;; ║  glow g2 asks: what if positions were numbered like place value?        ║
;; ║                                                                          ║
;; ║  team: teamtreasure02 (taurus ♉ / II. the high priestess)              ║
;; ║                                                                          ║
;; ╚══════════════════════════════════════════════════════════════════════════╝

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ WHY REVERSED INDEXING?                                                  │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; hey, remember learning about the "ones place" and "tens place" in school?
;;
;;   hundreds  tens  ones
;;      4       2     7
;;
;; we START at the ones place (rightmost) and carry LEFT when needed!
;;
;; **grainorder works the same way:**
;;
;;   k  j  h  g  d  b
;;   6  5  4  3  2  1    ← position numbers
;;   ↑              ↑
;;   deepest    start here! (like "ones place")
;;
;; **position 1 = rightmost = "ones place" = where we START**
;; **position 6 = leftmost = "millions place" = deepest layer**
;;
;; when we can't decrement position 1, we carry to position 2
;; when we can't decrement position 2, we carry to position 3
;; just like regular counting! 19 → 20 (carry from ones to tens)
;;
;; **for math friends:**
;; position 1 = 10^0 = 1        (ones place)
;; position 2 = 10^1 = 10       (tens place)
;; position 3 = 10^2 = 100      (hundreds place)
;; position 4 = 10^3 = 1000     (thousands place)
;; position 5 = 10^4 = 10000    (ten-thousands place)
;; position 6 = 10^5 = 100000   (hundred-thousands place)
;;
;; does this make sense? we're counting backwards, just like place value! ⚒️

(require-builtin steel/base)

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ POSITION ↔ INDEX CONVERSION                                             │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; hey, here's the key insight:
;; - positions: 1, 2, 3, 4, 5, 6 (human counting, right to left)
;; - indexes: 5, 4, 3, 2, 1, 0 (computer counting, left to right)
;;
;; **the formula:**
;; index = 6 - position
;; position = 6 - index
;;
;; **examples:**
;; position 1 (rightmost "ones place") → index 5
;; position 6 (leftmost "deepest") → index 0

(define-syntax pos->idx
  ;; convert position (1-6) to index (5-0)
  ;; position 1 → index 5 (rightmost)
  ;; position 6 → index 0 (leftmost)
  (syntax-rules ()
    [(pos->idx position)
     (- 6 position)]))

(define-syntax idx->pos
  ;; convert index (0-5) to position (6-1)
  ;; index 0 → position 6 (leftmost)
  ;; index 5 → position 1 (rightmost)
  (syntax-rules ()
    [(idx->pos index)
     (- 6 index)]))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ POSITION ACCESS MACROS (1-6, reversed!)                                 │
;; └────────────────────────────────────────────────────────────────────────┘

(define-syntax char-at-pos
  ;; get character at position (1-6, reversed indexing)
  ;;
  ;; hey, this macro makes it easy to say "give me the character at
  ;; position 1" (the RIGHTMOST one) or "position 6" (the LEFTMOST one).
  ;;
  ;; **example with "kjhgdb":**
  ;; (char-at-pos 1 "kjhgdb") → #\b (rightmost, "ones place")
  ;; (char-at-pos 6 "kjhgdb") → #\k (leftmost, "deepest")
  ;;
  ;; **why a macro?**
  ;; it lets us write natural numbers (1-6) in our code, but steel
  ;; automatically converts them to computer indexing (5-0) at compile time.
  ;; no runtime overhead! ⚒️
  (syntax-rules ()
    [(char-at-pos pos str)
     (string-ref str (pos->idx pos))]))

(define-syntax left-of-pos
  ;; get substring LEFT of position (all positions GREATER than this one)
  ;;
  ;; hey, imagine you want everything to the left of position 3 in "kjhgdb".
  ;; "left of position 3" means positions 4, 5, 6 (the deeper layers).
  ;;
  ;; **example with "kjhgdb":**
  ;;   k  j  h  g  d  b
  ;;   6  5  4  3  2  1
  ;;            ↑
  ;;         pos 3
  ;;   ← "kjh" (positions 6, 5, 4)
  ;;
  ;; (left-of-pos 1 "kjhgdb") → "kjhgd" (positions 6, 5, 4, 3, 2)
  ;; (left-of-pos 3 "kjhgdb") → "kjh" (positions 6, 5, 4)
  ;; (left-of-pos 6 "kjhgdb") → "" (nothing to the left of deepest)
  (syntax-rules ()
    [(left-of-pos pos str)
     (substring str 0 (pos->idx pos))]))

(define-syntax right-of-pos
  ;; get substring RIGHT of position (all positions SMALLER than this one)
  ;;
  ;; hey, this is the opposite of `left-of-pos`. it gives you everything
  ;; to the RIGHT of a position (the shallower layers).
  ;;
  ;; **example with "kjhgdb":**
  ;;   k  j  h  g  d  b
  ;;   6  5  4  3  2  1
  ;;            ↑
  ;;         pos 3
  ;;              "db" → (positions 2, 1)
  ;;
  ;; (left-of-pos 6 "kjhgdb") → "jhgdb" (positions 5, 4, 3, 2, 1)
  ;; (left-of-pos 3 "kjhgdb") → "db" (positions 2, 1)
  ;; (left-of-pos 1 "kjhgdb") → "" (nothing to the right of "ones place")
  (syntax-rules ()
    [(right-of-pos pos str)
     (substring str (+ (pos->idx pos) 1) (string-length str))]))

(define-syntax from-pos-to-end
  ;; get substring FROM position to end (including position, going RIGHT)
  ;;
  ;; hey, sometimes you want a position AND everything after it (to the right).
  ;; that's what this macro does!
  ;;
  ;; **example with "kjhgdb":**
  ;; (from-pos-to-end 1 "kjhgdb") → "b" (just position 1)
  ;; (from-pos-to-end 3 "kjhgdb") → "gdb" (positions 3, 2, 1)
  ;; (from-pos-to-end 6 "kjhgdb") → "kjhgdb" (all positions)
  (syntax-rules ()
    [(from-pos-to-end pos str)
     (substring str (pos->idx pos) (string-length str))]))

(define-syntax up-to-and-including-pos
  ;; get substring from start UP TO and INCLUDING position (going LEFT)
  ;;
  ;; hey, this gives you everything from the deepest position through position N.
  ;;
  ;; **example with "kjhgdb":**
  ;; (up-to-and-including-pos 1 "kjhgdb") → "kjhgdb" (all positions, 6 through 1)
  ;; (up-to-and-including-pos 3 "kjhgdb") → "kjhg" (positions 6 through 3)
  ;; (up-to-and-including-pos 6 "kjhgdb") → "k" (just position 6, the deepest)
  (syntax-rules ()
    [(up-to-and-including-pos pos str)
     (substring str 0 (+ (pos->idx pos) 1))]))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ POSITION CONSTANTS (for readability)                                    │
;; └────────────────────────────────────────────────────────────────────────┘

(define POS-ONES 1)         ;; position 1 (rightmost, like "ones place")
(define POS-TENS 2)         ;; position 2 (like "tens place")
(define POS-HUNDREDS 3)     ;; position 3 (like "hundreds place")
(define POS-THOUSANDS 4)    ;; position 4 (like "thousands place")
(define POS-TEN-THOUSANDS 5)  ;; position 5 (like "ten-thousands place")
(define POS-DEEPEST 6)      ;; position 6 (leftmost, deepest layer)

;; Aliases for algorithm clarity
(define POS-START 1)        ;; where we start (rightmost, "ones place")
(define POS-END 6)          ;; where we overflow (leftmost, "deepest")

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ EXPORTS                                                                 │
;; └────────────────────────────────────────────────────────────────────────┘

(provide
  pos->idx
  idx->pos
  char-at-pos
  left-of-pos
  right-of-pos
  from-pos-to-end
  up-to-and-including-pos
  POS-ONES
  POS-TENS
  POS-HUNDREDS
  POS-THOUSANDS
  POS-TEN-THOUSANDS
  POS-DEEPEST
  POS-START
  POS-END)
