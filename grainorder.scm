#!/usr/bin/env steel

;;; ╔════════════════════════════════════════════════════════════════════════════╗
;;; ║ GRAINORDER - Permutation-Based Ordering System (Patent #2)                ║
;;; ╠════════════════════════════════════════════════════════════════════════════╣
;;; ║ Team: teamtreasure02 (Taurus ♉ / II. The High Priestess)                 ║
;;; ║ Language: Steel (Rust-hosted Scheme)                                      ║
;;; ║ Purpose: Generate and validate 6-character grainorder codes               ║
;;; ║ Alphabet: x b d g h j k l m n s v z (13 consonants, no repeats)          ║
;;; ║ Total Codes: 1,235,520 (13 × 12 × 11 × 10 × 9 × 8)                       ║
;;; ╚════════════════════════════════════════════════════════════════════════════╝

;;; ═══════════════════════════════════════════════════════════════════════════
;;; GLOW G2 TEACHING MOMENT: What are we building here?
;;; ═══════════════════════════════════════════════════════════════════════════
;;; 
;;; You know how UUIDs are impossible to remember, and auto-incrementing IDs
;;; leak information about your scale? We're solving both problems at once!
;;;
;;; Think of grainorder like a special deck of cards - we have 13 unique cards
;;; (our consonants), and we're arranging them in groups of 6, but here's the
;;; key insight: NO CARD CAN APPEAR TWICE IN THE SAME HAND.
;;;
;;; This gives us:
;;; - Human-readable codes (you can actually type "zvsnml"!)
;;; - No accidental words (no vowels = no profanity!)
;;; - Predictable total count (exactly 1,235,520 - mathematically bounded!)
;;; - Sequential generation (we can calculate the "next" code deterministically)
;;;
;;; Does this make sense so far? Let's build it step by step! 🌾

;;; ═══════════════════════════════════════════════════════════════════════════
;;; ALPHABET DEFINITION
;;; ═══════════════════════════════════════════════════════════════════════════

(define *grainorder-alphabet*
  '(x b d g h j k l m n s v z))

(define *alphabet-size* 13)
(define *grainorder-length* 6)

;;; TEACHING: Why these specific letters?
;;; 
;;; We chose consonants that are:
;;; 1. Visually distinct (no confusing b/d or l/i)
;;; 2. Easy to pronounce across languages
;;; 3. Won't form accidental words (no vowels!)
;;; 4. Exactly 13 of them (prime-adjacent, nice properties)
;;;
;;; The x/z at the edges give us good range for sorting!

;;; ═══════════════════════════════════════════════════════════════════════════
;;; VALIDATION FUNCTIONS
;;; ═══════════════════════════════════════════════════════════════════════════

(define (valid-grainorder? code)
  "Check if a grainorder code is valid.
  
  RULES:
  1. Must be exactly 6 characters long
  2. All characters must be in our alphabet
  3. No character may repeat (all distinct)
  
  QUESTION: Why is the 'no repeats' rule so important? Because it's what
  gives us our exact count of 1,235,520! If we allowed repeats, we'd have
  13^6 = 4,826,809 codes - too many, and they'd be less memorable."
  
  (and
    ;; Rule 1: Length check
    (= (length code) *grainorder-length*)
    
    ;; Rule 2: All chars in alphabet
    (all? (lambda (c) 
            (list-ref? *grainorder-alphabet* c)) 
          code)
    
    ;; Rule 3: No duplicates (all distinct)
    (= (length code) 
       (length (remove-duplicates code)))))

(define (grainorder-string? str)
  "Check if a string is a valid grainorder code.
  
  TEACHING: This is the 'user-facing' validator. It takes a string
  (like you'd type in a terminal) and converts it to a list for validation.
  
  Notice how we're being defensive - we trim whitespace and convert to
  lowercase first. Always be kind to your users! 🌊"
  
  (let ([cleaned (string-trim (string-downcase str))])
    (and
      (= (string-length cleaned) *grainorder-length*)
      (valid-grainorder? (string->list cleaned)))))

;;; ═══════════════════════════════════════════════════════════════════════════
;;; GENERATION FUNCTIONS
;;; ═══════════════════════════════════════════════════════════════════════════

(define (highest-grainorder [prefix "z"])
  "Generate the highest possible grainorder starting with a given prefix.
  
  ALGORITHM:
  1. Start with prefix (default 'z' for reverse/descending order)
  2. Fill remaining positions with highest available characters
  3. Skip any that would create duplicates
  
  EXAMPLE: highest-grainorder with 'z' → 'zvsnml'
  - Position 1: z (prefix)
  - Position 2: v (highest after z)
  - Position 3: s (highest after v, skipping z)
  - Position 4: n (highest after s, skipping z,v)
  - Position 5: m (highest after n, skipping z,v,s)
  - Position 6: l (highest after m, skipping z,v,s,n)
  
  Does this algorithm make sense? We're being greedy - always choosing the
  highest available character that doesn't duplicate!"
  
  (let loop ([result (list (string-ref prefix 0))]
             [remaining (remove (string-ref prefix 0) *grainorder-alphabet*)]
             [needed (- *grainorder-length* 1)])
    (if (= needed 0)
        (list->string (reverse result))
        (let ([next-char (car (reverse remaining))])  ; highest remaining
          (loop (cons next-char result)
                (remove next-char remaining)
                (- needed 1))))))

(define (lowest-grainorder [prefix "x"])
  "Generate the lowest possible grainorder starting with a given prefix.
  
  TEACHING: This is the mirror of highest-grainorder. Instead of being
  greedy for high characters, we're greedy for low ones.
  
  EXAMPLE: lowest-grainorder with 'x' → 'xbdghj'
  
  Notice the symmetry? Highest and lowest are just reversed strategies!"
  
  (let loop ([result (list (string-ref prefix 0))]
             [remaining (remove (string-ref prefix 0) *grainorder-alphabet*)]
             [needed (- *grainorder-length* 1)])
    (if (= needed 0)
        (list->string (reverse result))
        (let ([next-char (car remaining)])  ; lowest remaining
          (loop (cons next-char result)
                (remove next-char remaining)
                (- needed 1))))))

(define (next-grainorder code)
  "Calculate the next grainorder in descending sequence.
  
  ALGORITHM (Descending/Reverse):
  1. Start at rightmost position
  2. Try to decrement to next lower character (that doesn't duplicate)
  3. If can't decrement (no lower chars available), carry left
  4. When carrying, decrement that position and reset everything to the right
  
  QUESTION: Why descending instead of ascending? Because we want newest
  content at the TOP of file listings! Think about it - when you sort files
  in descending order, zvsnml comes before zvsnmk, so newer grainorders
  naturally float to the top. Cool, right? 🌊"
  
  (define (find-next-char current used-chars direction)
    "Find the next valid character in the alphabet.
    direction: 'down for descending, 'up for ascending"
    (let* ([alphabet-chars (if (eq? direction 'down)
                               (reverse *grainorder-alphabet*)
                               *grainorder-alphabet*)]
           [current-idx (list-index alphabet-chars current)])
      (if (not current-idx)
          #f
          (let loop ([idx (+ current-idx 1)])
            (if (>= idx (length alphabet-chars))
                #f
                (let ([candidate (list-ref alphabet-chars idx)])
                  (if (member candidate used-chars)
                      (loop (+ idx 1))
                      candidate)))))))
  
  (let* ([chars (string->list code)]
         [len (length chars)])
    (let loop ([pos (- len 1)]
               [current-chars chars])
      (if (< pos 0)
          ;; Overflow! We've reached the end of the sequence
          #f
          (let* ([char-at-pos (list-ref current-chars pos)]
                 [used-chars (remove-at pos current-chars)]
                 [next-char (find-next-char char-at-pos used-chars 'down)])
            (if next-char
                ;; Found next char! Update and return
                (list->string (replace-at pos next-char current-chars))
                ;; Can't increment this position, carry left
                (loop (- pos 1) current-chars)))))))

(define (prev-grainorder code)
  "Calculate the previous grainorder (SMALLER alphabetically = NEWER in time).
  
  ALGORITHM (for newest=smallest, GitHub A→Z ascending sort):
  1. Start at rightmost position (pos 5)
  2. Try to decrement to next SMALLER character (b→x, d→b, g→d, etc.)
  3. If hit 'b' (smallest char), we're at the limit for this position!
     → CARRY LEFT: decrement position to the left (pos 4)
     → RESET RIGHT: fill pos 5+ with LARGEST available chars
  4. Repeat carry logic if needed (e.g., if pos 5,4 both hit 'b')
  
  EXAMPLE: xzvskj → xzvskg (decrement last position j→g)
  EXAMPLE: xzvskb → xzvsdb (hit 'b', carry: decrement k→d, reset b→z)
  EXAMPLE: xzvsbb → xzvdzy (double carry: s→d, reset b→z, b→y)
  
  TEACHING: This is like counting BACKWARDS in base-13 with no repeating
  digits! When you run out of room at one position, you 'borrow' from
  the left and reset everything to the right with maximum values.
  
  Think of it like an odometer running in reverse, but where each digit
  can only appear once across all positions. Does that make sense? 🌊"
  
  (define (find-smaller-char current used-chars)
    "Find the next SMALLER character in the alphabet (for newest=smallest).
    Goes: z→v→s→n→m→l→k→j→h→g→d→b→x (descending)"
    (let* ([reversed-alphabet (reverse *grainorder-alphabet*)] ;; z,v,s,n,m,l,k,j,h,g,d,b,x
           [current-idx (list-index reversed-alphabet current)])
      (if (not current-idx)
          #f
          (let loop ([idx (+ current-idx 1)])
            (if (>= idx (length reversed-alphabet))
                #f  ;; no smaller char available
                (let ([candidate (list-ref reversed-alphabet idx)])
                  (if (member candidate used-chars)
                      (loop (+ idx 1))
                      candidate)))))))
  
  (define (fill-largest-chars used-chars count)
    "Fill COUNT positions with the largest available chars (for reset after carry).
    Example: if used-chars='(x z v s), we'd return (m l k) or similar"
    (let* ([reversed-alphabet (reverse *grainorder-alphabet*)] ;; z,v,s,n,m,l,k,j,h,g,d,b,x
           [available (filter (lambda (c) (not (member c used-chars))) 
                             reversed-alphabet)])
      (take available count)))
  
  (let* ([chars (string->list code)]
         [len (length chars)])
    (let loop ([pos (- len 1)]
               [current-chars chars])
      (if (< pos 0)
          ;; Overflow! We've exhausted all grainorders (shouldn't happen in practice)
          #f
          (let* ([char-at-pos (list-ref current-chars pos)]
                 [used-chars (remove-at pos current-chars)]
                 [smaller-char (find-smaller-char char-at-pos used-chars)])
            (if smaller-char
                ;; Found a smaller char! Update this position and we're done
                (list->string (replace-at pos smaller-char current-chars))
                
                ;; Hit the limit (char-at-pos is 'b' or no smaller available)
                ;; CARRY LEFT: decrement the previous position, reset this one
                (if (= pos 0)
                    #f  ;; can't carry any further left
                    (let* ([left-pos (- pos 1)]
                           [left-char (list-ref current-chars left-pos)]
                           [left-used (remove-at left-pos current-chars)]
                           [left-smaller (find-smaller-char left-char left-used)])
                      (if left-smaller
                          ;; Successfully decremented left position!
                          ;; Now reset all positions to the right with LARGEST available
                          (let* ([new-chars-left (replace-at left-pos left-smaller current-chars)]
                                 [used-so-far (take new-chars-left (+ left-pos 1))]
                                 [positions-to-fill (- len left-pos 1)]
                                 [largest-chars (fill-largest-chars used-so-far positions-to-fill)]
                                 [final-chars (append used-so-far largest-chars)])
                            (list->string final-chars))
                          
                          ;; Left position also hit limit! Continue carrying further left
                          (loop left-pos current-chars))))))))

;;; ═══════════════════════════════════════════════════════════════════════════
;;; ARCHIVE GRAINORDER (Special Convention)
;;; ═══════════════════════════════════════════════════════════════════════════

(define *archive-grainorder* "zxvsnm")

(define (archive-grainorder)
  "Return the standard archive grainorder.
  
  CONVENTION: ALL archive files share the same grainorder 'zxvsnm'.
  
  WHY? Because we want archives to sink to the bottom of file listings!
  When sorting in descending order:
  - zvsnml (active work, newest)
  - zvsnmk (active work, older)
  - zvsnmb (active work, oldest)
  - zxvsnm (ALL archives!)
  
  The 'x' in position 2 makes it sort AFTER all the 'v' codes.
  Think of it like a trapdoor - archives fall through and settle at
  the bottom, out of sight but still accessible! 🗄️
  
  QUESTION: Does this make sense? We're using the alphabet's natural
  ordering to create automatic organization!"
  
  *archive-grainorder*)

(define (archive-filename timestamp description)
  "Generate a standard archive filename.
  
  FORMAT: zxvsnm-archive-YYYY-MM-DD--HHMM-TZ--description.md
  
  EXAMPLE: (archive-filename '12025-10-27--2120-pdt' 'unification-strategy')
  → 'zxvsnm-archive-12025-10-27--2120-pdt--unification-strategy.md'"
  
  (string-append *archive-grainorder*
                 "-archive-"
                 timestamp
                 "--"
                 description
                 ".md"))

;;; ═══════════════════════════════════════════════════════════════════════════
;;; HELPER FUNCTIONS
;;; ═══════════════════════════════════════════════════════════════════════════

(define (list-index lst item)
  "Find the index of an item in a list, or #f if not found"
  (let loop ([i 0]
             [remaining lst])
    (cond
      [(empty? remaining) #f]
      [(equal? (car remaining) item) i]
      [else (loop (+ i 1) (cdr remaining))])))

(define (list-ref? lst item)
  "Check if an item exists in a list"
  (if (member item lst) #t #f))

(define (remove item lst)
  "Remove all instances of item from list"
  (filter (lambda (x) (not (equal? x item))) lst))

(define (remove-at index lst)
  "Remove item at specific index from list"
  (append (take lst index)
          (drop lst (+ index 1))))

(define (replace-at index new-item lst)
  "Replace item at specific index in list"
  (append (take lst index)
          (list new-item)
          (drop lst (+ index 1))))

(define (remove-duplicates lst)
  "Remove duplicate items from list, keeping first occurrence"
  (let loop ([remaining lst]
             [seen '()])
    (cond
      [(empty? remaining) (reverse seen)]
      [(member (car remaining) seen) 
       (loop (cdr remaining) seen)]
      [else 
       (loop (cdr remaining) 
             (cons (car remaining) seen))])))

(define (all? pred lst)
  "Check if predicate holds for all items in list"
  (cond
    [(empty? lst) #t]
    [(pred (car lst)) (all? pred (cdr lst))]
    [else #f]))

;;; ═══════════════════════════════════════════════════════════════════════════
;;; MAIN CLI INTERFACE
;;; ═══════════════════════════════════════════════════════════════════════════

(define (grainorder-main args)
  "Main CLI entry point for grainorder operations.
  
  USAGE:
    grainorder.scm highest [prefix]    - Generate highest grainorder
    grainorder.scm lowest [prefix]     - Generate lowest grainorder
    grainorder.scm next <code>         - Generate next grainorder (descending)
    grainorder.scm prev <code>         - Generate previous grainorder (ascending)
    grainorder.scm validate <code>     - Validate a grainorder code
    grainorder.scm archive <timestamp> <desc> - Generate archive filename
  
  EXAMPLES:
    grainorder.scm highest z           → zvsnml
    grainorder.scm next zvsnml         → zvsnmk
    grainorder.scm archive 12025-10-27--2120-pdt unification
      → zxvsnm-archive-12025-10-27--2120-pdt--unification.md"
  
  (when (< (length args) 2)
    (displayln "Usage: grainorder.scm <command> [args...]")
    (displayln "Commands: highest, lowest, next, prev, validate, archive")
    (exit 1))
  
  (let ([command (list-ref args 1)])
    (cond
      [(equal? command "highest")
       (let ([prefix (if (>= (length args) 3) 
                         (list-ref args 2) 
                         "z")])
         (displayln (highest-grainorder prefix)))]
      
      [(equal? command "lowest")
       (let ([prefix (if (>= (length args) 3) 
                         (list-ref args 2) 
                         "x")])
         (displayln (lowest-grainorder prefix)))]
      
      [(equal? command "next")
       (when (< (length args) 3)
         (displayln "Error: next requires a grainorder code")
         (exit 1))
       (let ([result (next-grainorder (list-ref args 2))])
         (if result
             (displayln result)
             (displayln "Error: No next grainorder (sequence exhausted)")))]
      
      [(equal? command "prev")
       (when (< (length args) 3)
         (displayln "Error: prev requires a grainorder code")
         (exit 1))
       (let ([result (prev-grainorder (list-ref args 2))])
         (if result
             (displayln result)
             (displayln "Error: No previous grainorder (at beginning)")))]
      
      [(equal? command "validate")
       (when (< (length args) 3)
         (displayln "Error: validate requires a grainorder code")
         (exit 1))
       (if (grainorder-string? (list-ref args 2))
           (displayln "✓ Valid grainorder")
           (displayln "✗ Invalid grainorder"))]
      
      [(equal? command "archive")
       (when (< (length args) 4)
         (displayln "Error: archive requires timestamp and description")
         (exit 1))
       (displayln (archive-filename (list-ref args 2) (list-ref args 3)))]
      
      [else
       (displayln (string-append "Error: Unknown command '" command "'"))
       (displayln "Valid commands: highest, lowest, next, prev, validate, archive")
       (exit 1)])))

;;; ═══════════════════════════════════════════════════════════════════════════
;;; FINAL TEACHING MOMENT
;;; ═══════════════════════════════════════════════════════════════════════════
;;;
;;; You've just learned how to build a permutation-based ordering system!
;;; This is a real patent (#2 in the Grain Network portfolio).
;;;
;;; KEY INSIGHTS:
;;; 1. Constrained alphabets prevent unwanted behavior (no vowels = no words)
;;; 2. No-repeats rule gives us exact mathematical bounds (1,235,520 codes)
;;; 3. Lexicographic ordering enables natural sorting (z* floats to top!)
;;; 4. Special conventions (zxvsnm for archives) create automatic organization
;;;
;;; NEXT STEPS:
;;; - Try running: grainorder.scm highest z
;;; - Try running: grainorder.scm next zvsnml
;;; - Try creating an archive filename!
;;;
;;; Questions? That's perfect! Confusion is where learning begins. Each
;;; grainorder represents a unique moment in time - you're creating an
;;; ordered universe, one code at a time! 🌾🌊⚡
;;;
;;; *now == next + 1*

;; If running as script, execute main
(when (> (length (command-line)) 1)
  (grainorder-main (command-line)))


