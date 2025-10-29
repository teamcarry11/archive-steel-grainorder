;; ╔══════════════════════════════════════════════════════════════════════════╗
;; ║                         GRAINORDER                                       ║
;; ║           permutation-based chronological ordering system                ║
;; ║              "smaller codes rise higher in A→Z sort"                     ║
;; ║                                                                          ║
;; ║  team: teamtreasure02 (taurus ♉ / II. the high priestess)              ║
;; ║  grainbranch: 12025-10-29--0810-pdt--moon-shravana                      ║
;; ║                                                                          ║
;; ╚══════════════════════════════════════════════════════════════════════════╝

(require-builtin steel/base)
(require "grainorder-macros.scm")

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ WHY GRAINORDER EXISTS                                                   │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; hey, imagine you have markdown files on github. github sorts them A→Z.
;; you want the NEWEST files at the TOP. how do you do that?
;;
;; give newer files SMALLER prefixes! like this:
;;   aaa-newest.md   ← appears first (smallest prefix)
;;   bbb-middle.md   ← appears second  
;;   zzz-oldest.md   ← appears last (largest prefix)
;;
;; **grainorder is a system for generating these prefixes:**
;; - 6 characters from a 13-letter alphabet (xbdghjklmnsvz)
;; - all characters unique (no repeats!)
;; - 1,235,520 possible codes
;; - human-readable and sortable
;;
;; the core operation is `prev-grainorder`: given a code, what's the next
;; SMALLER one? smaller codes appear HIGHER in github's A→Z sort!
;;
;; does this make sense? we're using alphabetical sorting to show time! ⚒️

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ CONSTANTS                                                               │
;; └────────────────────────────────────────────────────────────────────────┘

(define ALPHABET "xbdghjklmnsvz")  ; 13 consonants, visually distinct
(define LENGTH 6)                   ; 6-character codes
(define MAX-CODES 1235520)          ; 13×12×11×10×9×8

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ UTILITIES - alphabet operations                                         │
;; └────────────────────────────────────────────────────────────────────────┘

(define (char-position c)
  ;; find position of character in alphabet (0-12)
  ;; x=0(smallest) ... z=12(largest)
  (let loop ([i 0])
    (cond
      [(>= i (string-length ALPHABET)) -1]
      [(char=? (string-ref ALPHABET i) c) i]
      [else (loop (+ i 1))])))

(define (char-in? str c)
  ;; check if character appears in string
  (let loop ([i 0])
    (cond
      [(>= i (string-length str)) #f]
      [(char=? (string-ref str i) c) #t]
      [else (loop (+ i 1))])))

(define (find-smaller c forbidden)
  ;; find next SMALLER character than c, not in forbidden string
  ;; smaller = earlier in alphabet = lower index
  (let ([pos (char-position c)])
    (if (< pos 0)
        #f
        (let try ([i (- pos 1)])
          (if (< i 0)
              #f
              (let ([candidate (string-ref ALPHABET i)])
                (if (char-in? forbidden candidate)
                    (try (- i 1))
                    candidate)))))))

(define (find-largest forbidden)
  ;; find LARGEST character not in forbidden string
  ;; largest = latest in alphabet = highest index
  (let try ([i (- (string-length ALPHABET) 1)])
    (if (< i 0)
        #f
        (let ([candidate (string-ref ALPHABET i)])
          (if (char-in? forbidden candidate)
              (try (- i 1))
              candidate)))))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ CORE ALGORITHM - prev-grainorder (reversed indexing, like place value!)│
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **this is the heart of grainorder!**
;;
;; given a grainorder like "xzvsnm", return the next SMALLER one "xzvsnl".
;; smaller codes appear HIGHER in github's A→Z sort.
;;
;; **algorithm (using place-value thinking!):**
;; 1. start at position 1 (rightmost, like "ones place")
;; 2. try to decrement it
;; 3. if we can't, CARRY LEFT to position 2 (like "tens place"), then 3, 4, 5, 6
;; 4. when we decrement position N, reset positions (N-1)..1 to LARGEST available
;;
;; **why reset to largest?**
;; this maximizes the "room" between grainorders! when we decrement position 2,
;; we want position 1 to be as LARGE as possible, giving us maximum space
;; for future decrements.
;;
;; **example with "xzvsnb":**
;;   x  z  v  s  n  b
;;   6  5  4  3  2  1  ← positions (place-value style!)
;;
;;   position 1 = 'b' (smallest in alphabet!)
;;   can't decrement b, so CARRY LEFT to position 2
;;   position 2 = 'n' → decrement to 'm' (next smaller not in "xzvs")
;;   position 1: reset to LARGEST not in "xzvsm" = 'n'
;;   result: xzvsmn ✓
;;
;; **true minimum: bdghjk**
;;   b  d  g  h  j  k
;;   6  5  4  3  2  1
;;
;;   when we try to decrement position 1 from 'k', we can't find anything smaller
;;   we carry ALL THE WAY to position 6, still can't decrement
;;   OVERFLOW! ⚒️
;;
;; does this feel like regular counting with carrying? that's the idea! 🌾

(define (prev-grainorder current)
  (let try-position ([pos POS-START])  ; start at position 1 (rightmost, "ones place")
    (if (> pos POS-END)
        #f  ; overflow! we carried past position 6 (the deepest)
        (let* ([left (left-of-pos pos current)]              ; everything to the left (deeper positions)
               [char-here (char-at-pos pos current)]          ; character at this position
               [smaller (find-smaller char-here left)])       ; try to find smaller unused char
          (if smaller
              ;; found smaller char! use it and reset positions to right (shallower)
              (let reset-right ([p (- pos 1)]                 ; start at position ONE SHALLOWER
                                 [built (string-append left (string smaller))])
                (if (< p POS-START)                           ; past position 1 (shallowest)?
                    built                                      ; done!
                    (let ([largest (find-largest built)])     ; find largest unused char
                      (if largest
                          (reset-right (- p 1) (string-append built (string largest)))
                          built))))
              ;; no smaller char, carry LEFT (go deeper)
              (try-position (+ pos 1)))))))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ VALIDATION                                                              │
;; └────────────────────────────────────────────────────────────────────────┘

(define (all-valid-chars? chars)
  ;; check if all chars are in alphabet
  (or (null? chars)
      (and (>= (char-position (car chars)) 0)
           (all-valid-chars? (cdr chars)))))

(define (all-unique? chars)
  ;; check if all chars are unique (no duplicates)
  (or (null? chars)
      (and (not (member (car chars) (cdr chars)))
           (all-unique? (cdr chars)))))

(define (valid-grainorder? s)
  ;; check if string is a valid grainorder
  ;; rules: 6 chars, all from alphabet, all unique
  (and (string? s)
       (= (string-length s) LENGTH)
       (let ([chars (string->list s)])
         (and (all-valid-chars? chars)
              (all-unique? chars)))))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ EXPORTS                                                                 │
;; └────────────────────────────────────────────────────────────────────────┘

(provide
  ALPHABET
  LENGTH
  MAX-CODES
  prev-grainorder
  valid-grainorder?
  char-position
  find-smaller
  find-largest)
