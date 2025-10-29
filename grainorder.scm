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
;; does this make sense? we're using alphabetical sorting to show time! 🦀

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
;; │ CORE ALGORITHM - prev-grainorder                                        │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **this is the heart of grainorder!**
;;
;; given a grainorder like "xzvsnm", return the next SMALLER one "xzvsnl".
;; smaller codes appear HIGHER in github's A→Z sort.
;;
;; **algorithm:**
;; 1. try to decrement position 5 (rightmost)
;; 2. if we can't, carry left to position 4, then 3, 2, 1, 0
;; 3. when we decrement position N, reset positions N+1..5 to LARGEST available
;;
;; **why reset to largest?**
;; this maximizes the "room" between grainorders! when we decrement position 4,
;; we want positions 5 to be as LARGE as possible, giving us maximum space
;; for future decrements of position 5.
;;
;; **example: xzvsnb → ?**
;;   pos5='b' (smallest in alphabet!)
;;   can't decrement b, so carry left
;;   pos4='n' → decrement to 'm' (next smaller not in "xzvs")
;;   pos5: reset to LARGEST not in "xzvsm" = 'n'
;;   result: xzvsmn ✓

(define (prev-grainorder current)
  (let try-position ([pos 5])
    (if (< pos 0)
        #f  ; overflow!
        (let* ([left (substring current 0 pos)]
               [char-at-pos (string-ref current pos)]
               [smaller (find-smaller char-at-pos left)])
          (if smaller
              ;; found smaller char! use it and reset positions to right
              (let reset-right ([p (+ pos 1)]
                                 [built (string-append left (string smaller))])
                (if (>= p 6)
                    built
                    (let ([largest (find-largest built)])
                      (if largest
                          (reset-right (+ p 1) (string-append built (string largest)))
                          built))))
              ;; no smaller char, carry left
              (try-position (- pos 1)))))))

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
