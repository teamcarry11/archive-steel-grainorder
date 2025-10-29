;; ╔══════════════════════════════════════════════════════════════════════════╗
;; ║                    GRAINORDER REBALANCE (STEEL)                          ║
;; ║           rebalance grainorder prefixes for chronological sorting        ║
;; ║                "newest files get smallest grainorders"                   ║
;; ║                                                                          ║
;; ║  glow g2 asks: what if github's A→Z sort showed newest files first?     ║
;; ║                                                                          ║
;; ║  strategy: START from xzvsnm (largest) for OLDEST file,                 ║
;; ║            work BACKWARDS to smallest for NEWEST file                    ║
;; ║            this maximizes "head-insert" space for future files!          ║
;; ║                                                                          ║
;; ║  team: teamtreasure02 (taurus ♉ / II. the high priestess)              ║
;; ║                                                                          ║
;; ╚══════════════════════════════════════════════════════════════════════════╝

(require "grainorder-specs.scm")
(require "steel-fs.scm")
(require "steel-strings.scm")
(require-builtin steel/base)

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ WHY THIS EXISTS                                                         │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; hey, let's talk about the problem we're solving from first principles.
;;
;; imagine you have a folder of markdown files on github. github sorts them
;; alphabetically (A→Z). you want the NEWEST files at the TOP of the list.
;;
;; how do you make that happen? by giving newer files SMALLER prefixes!
;;
;; **example:**
;; ├── aaa-newest.md      ← appears first (smallest prefix)
;; ├── bbb-middle.md      ← appears second
;; └── zzz-oldest.md      ← appears last (largest prefix)
;;
;; **our system (grainorder):**
;; we use 6-character codes from a 13-letter alphabet (xbdghjklmnsvz).
;; newest files get codes like "xbdghj", oldest get codes like "xzvsnm".
;;
;; **the rebalance problem:**
;; over time, files accumulate with inconsistent grainorders. maybe you
;; manually assigned them, or ran the script multiple times. now you want
;; to FIX the ordering - assign proper grainorders based on timestamps.
;;
;; **this script solves it!**
;; 1. find all grainorder files in a directory
;; 2. extract their timestamps
;; 3. sort by timestamp (newest first)
;; 4. assign new grainorders (smallest to newest)
;; 5. rename all files with their new prefixes
;;
;; does this make sense? we're making github's sort work FOR us! 🦀

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ FILENAME PARSING - extract grainorder and timestamp                     │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; our filenames follow a pattern:
;; xzvskh-12025-10-29--0810-pdt--steel-code-philosophy.md
;; └─┬──┘ └───┬───┘ └─┬┘ └┬┘
;;   │        │       │    └─ time (HHmm)
;;   │        │       └────── day
;;   │        └────────────── year-month
;;   └─────────────────────── grainorder (6 chars)
;;
;; we need to parse this to extract:
;; - grainorder: "xzvskh"
;; - timestamp: "1202510290810" (YYYYMMDDHHmm)
;; - rest: everything after the grainorder

(define (parse-grainorder-filename filename)
  ;; parse a grainorder filename into its components
  ;;
  ;; **input:** "xzvskh-12025-10-29--0810-pdt--doc.md"
  ;; **output:** hash with keys:
  ;;   "filename" => "xzvskh-12025-10-29--0810-pdt--doc.md"
  ;;   "grainorder" => "xzvskh"
  ;;   "timestamp" => "1202510290810"
  ;;   "rest" => "-12025-10-29--0810-pdt--doc.md"
  ;;
  ;; **returns:** hash or #f if parsing fails
  
  ;; extract grainorder (first 6 characters)
  (if (< (string-length filename) 6)
      #f
      (let ([grainorder (substring filename 0 6)])
        ;; check if it's a valid grainorder
        (if (not (valid-grainorder-string? grainorder))
            #f
            ;; extract the rest
            (let ([rest (substring filename 6)])
              ;; parse timestamp: -12025-10-29--0810-pdt-
              ;; pattern: -YYYYY-MM-DD--HHmm-tz-
              (let ([parts (string-split rest "-")])
                (if (< (length parts) 5)
                    #f
                    (let ([year (list-ref parts 1)]
                          [month (list-ref parts 2)]
                          [day (list-ref parts 3)]
                          [time-tz (list-ref parts 4)])
                      ;; time-tz is like "0810-pdt" or just "0810"
                      (let ([time (car (string-split time-tz "-"))])
                        (let ([timestamp (string-append year month day time)])
                          (if (valid-timestamp? timestamp)
                              (hash "filename" filename
                                    "grainorder" grainorder
                                    "timestamp" timestamp
                                    "rest" rest)
                              #f)))))))))))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ PREV-GRAINORDER - the core algorithm                                    │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; this is the HEART of the rebalance logic! let's understand it deeply.
;;
;; **the problem:**
;; given a grainorder like "xzvsnm", what's the next SMALLER one?
;;
;; **why this is hard:**
;; grainorders are like numbers, but:
;; 1. they use a 13-letter alphabet (not 10 digits)
;; 2. all 6 characters must be UNIQUE (no repeats!)
;; 3. we're counting BACKWARDS (decrementing)
;;
;; **the solution:**
;; think of it like subtracting 1 from a number, but in base-13 with unique
;; digits:
;;
;; 1. try to decrement the rightmost character
;; 2. if we can't (already at 'x', the smallest), CARRY LEFT
;; 3. when we carry, RESET all positions to the right with the LARGEST
;;    available characters
;;
;; **example walkthrough:**
;; xzvsnm (start)
;;   → try to decrement 'm' (rightmost)
;;   → previous char in alphabet before 'm' is 'l'
;;   → result: xzvsnl
;;
;; xzvsnl (continue)
;;   → try to decrement 'l'
;;   → previous char before 'l' is 'k'  
;;   → result: xzvsnk
;;
;; xbdghj (at the edge!)
;;   → try to decrement 'j'
;;   → previous char before 'j' is 'h', but 'h' is already used!
;;   → try 'g', but 'g' is already used!
;;   → try 'd', but 'd' is already used!
;;   → can't decrement position 5, CARRY LEFT to position 4
;;   → decrement 'h' → 'g', but 'g' is used! → 'b', but 'b' is used!
;;   → ... (complex carry logic)
;;
;; does this make sense? it's like counting backwards with unique digits! 🦀

(define (char-index alphabet char)
  ;; find index of char in alphabet string
  ;; returns -1 if not found
  (let loop ([i 0])
    (cond
      [(>= i (string-length alphabet)) -1]
      [(char=? char (string-ref alphabet i)) i]
      [else (loop (+ i 1))])))

(define (char-at alphabet idx)
  ;; get character at index in alphabet
  (string-ref alphabet idx))

(define (prev-grainorder current)
  ;; generate the next SMALLER grainorder (work backwards)
  ;;
  ;; **input:** "xzvsnm" (a 6-char grainorder string)
  ;; **output:** "xzvsnl" (the next smaller grainorder)
  ;;           or #f if we can't go smaller (overflow)
  ;;
  ;; **algorithm:**
  ;; 1. start from rightmost position (pos 5)
  ;; 2. try to find a smaller character not already used
  ;; 3. if found: update that position, reset all positions to the right
  ;;              with largest available chars
  ;; 4. if not found: carry left (move to pos-1) and try again
  ;; 5. if we fall off the left edge (pos < 0): overflow, return #f
  
  (let ([alphabet GRAINORDER-ALPHABET]
        [current-arr (list->vector (string->list current))])
    
    ;; helper: is char already used in positions 0..exclude-pos-1?
    (define (char-used? char exclude-pos)
      (let loop ([i 0])
        (cond
          [(>= i exclude-pos) #f]
          [(char=? char (vector-ref current-arr i)) #t]
          [else (loop (+ i 1))])))
    
    ;; helper: find largest available char not in used-positions
    (define (largest-available-char used-positions)
      (let loop ([idx (- (string-length alphabet) 1)])
        (if (< idx 0)
            #f
            (let ([candidate (char-at alphabet idx)])
              (if (char-used? candidate used-positions)
                  (loop (- idx 1))
                  candidate)))))
    
    ;; main decrement logic
    (let try-position ([pos 5])
      (if (< pos 0)
          ;; overflow! can't go any smaller
          #f
          ;; try to decrement position pos
          (let* ([current-char (vector-ref current-arr pos)]
                 [current-idx (char-index alphabet current-char)])
            ;; search for smaller char (move left in alphabet)
            (let try-char ([candidate-idx (- current-idx 1)])
              (if (< candidate-idx 0)
                  ;; no valid smaller char at this position, carry left
                  (try-position (- pos 1))
                  ;; check if candidate is already used
                  (let ([candidate-char (char-at alphabet candidate-idx)])
                    (if (char-used? candidate-char pos)
                        ;; candidate already used, try next smaller
                        (try-char (- candidate-idx 1))
                        ;; found valid char! update position
                        (begin
                          ;; set position pos to candidate
                          (vector-set! current-arr pos candidate-char)
                          
                          ;; reset all positions to the right with largest available
                          (let reset ([reset-pos (+ pos 1)])
                            (when (< reset-pos 6)
                              (let ([largest (largest-available-char reset-pos)])
                                (when largest
                                  (vector-set! current-arr reset-pos largest)
                                  (reset (+ reset-pos 1))))))
                          
                          ;; return new grainorder as string
                          (list->string (vector->list current-arr))))))))))))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ SORTING - order files by timestamp                                      │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; we need to sort file entries by timestamp (newest first). steel has a
;; built-in sort, but we need to tell it HOW to compare our entries.

(define (sort-file-entries-by-timestamp entries)
  ;; sort file entries by timestamp (newest first = largest timestamp)
  ;;
  ;; **input:** list of file-entry hashes
  ;; **output:** sorted list (newest first)
  (sort entries
        (lambda (a b)
          (let ([ts-a (hash-ref a "timestamp")]
                [ts-b (hash-ref b "timestamp")])
            ;; descending order: larger timestamps first
            (string>? ts-a ts-b)))))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ GRAINORDER GENERATION - assign new grainorders                          │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; now we have sorted entries. we need to assign them new grainorders:
;; - newest file (first in list) gets SMALLEST grainorder
;; - oldest file (last in list) gets LARGEST grainorder (xzvsnm)
;;
;; **strategy:**
;; 1. start from xzvsnm (largest)
;; 2. generate N grainorders by calling prev-grainorder repeatedly
;; 3. reverse the list (so smallest is first)
;; 4. assign to our sorted entries

(define (generate-grainorder-sequence count)
  ;; generate COUNT grainorders, working backwards from xzvsnm
  ;;
  ;; **input:** 5
  ;; **output:** '("xzvskd" "xzvskh" "xzvskj" "xzvskl" "xzvskm")
  ;;             (sorted smallest to largest, ready to assign to newest first)
  
  ;; first, generate backwards (largest to smallest)
  (let generate ([current "xzvsnm"]
                 [remaining count]
                 [acc '()])
    (if (<= remaining 0)
        ;; reverse so smallest is first
        (reverse acc)
        ;; generate next smaller
        (let ([next (prev-grainorder current)])
          (if next
              (generate next (- remaining 1) (cons current acc))
              ;; overflow! not enough grainorders
              (error (string-append "ran out of grainorders! need " 
                                   (number->string count) 
                                   " but only have " 
                                   (number->string GRAINORDER-MAX-CODES))))))))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ REBALANCE PLAN - create rename operations                               │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; now we have:
;; - sorted file entries (newest first)
;; - new grainorders (smallest first)
;;
;; we need to create a plan: which files get which new names?

(define (create-rebalance-plan entries new-grainorders)
  ;; create a list of rename operations
  ;;
  ;; **input:** 
  ;;   entries: list of file-entry hashes
  ;;   new-grainorders: list of new grainorder strings
  ;;
  ;; **output:** list of rename-operation hashes
  (map (lambda (entry new-go)
         (let ([old-filename (hash-ref entry "filename")]
               [old-grainorder (hash-ref entry "grainorder")]
               [rest (hash-ref entry "rest")])
           (let ([new-filename (string-append new-go rest)])
             (hash "old-filename" old-filename
                   "new-filename" new-filename
                   "old-grainorder" old-grainorder
                   "new-grainorder" new-go))))
       entries
       new-grainorders))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ DISPLAY - show the plan to the user                                     │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; before we rename anything, show the user what will happen!
;; this prevents surprises and lets them verify the plan.

(define (display-rebalance-plan plan)
  ;; print a nice table showing the rebalance plan
  (displayln "")
  (displayln "╔════════════════════════════════════════════════╗")
  (displayln "║  GRAINORDER REBALANCE 🔄                       ║")
  (displayln "╚════════════════════════════════════════════════╝")
  (displayln "")
  (displayln (string-append "found " (number->string (length plan)) " files"))
  (displayln "")
  (displayln "rebalancing plan (newest → oldest):")
  (displayln "strategy: START from xzvsnm (largest) for OLDEST, work BACKWARDS to smallest for NEWEST")
  (displayln "")
  (displayln "  OLD        →  NEW         FILENAME")
  (displayln "  ─────────────────────────────────────────────────────")
  
  (for-each
    (lambda (op)
      (let ([old-go (hash-ref op "old-grainorder")]
            [new-go (hash-ref op "new-grainorder")]
            [filename (hash-ref op "new-filename")])
        ;; truncate filename for display
        (let ([display-name (if (> (string-length filename) 30)
                                (string-append (substring filename 0 27) "...")
                                filename)])
          (displayln (string-append "  " old-go " → " new-go "  " display-name)))))
    plan)
  
  (displayln ""))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ EXECUTION - perform the renames                                         │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; executing renames is tricky! if we're not careful, we could:
;; - overwrite existing files
;; - create conflicts (two files with same temp name)
;;
;; **solution:** two-pass rename
;; 1. first pass: rename all files to TEMP names
;; 2. second pass: rename TEMP names to final names
;;
;; this prevents conflicts!

(define (execute-rebalance-plan! plan)
  ;; execute the rebalance plan (rename all files)
  ;;
  ;; **warning:** this modifies the file system!
  
  (displayln "🔄 renaming files...")
  (displayln "")
  
  ;; first pass: rename to temp names
  (for-each
    (lambda (op idx)
      (let ([old-name (hash-ref op "old-filename")]
            [temp-name (string-append "TEMP_" (number->string idx) "_" old-name)])
        (rename-file old-name temp-name)))
    plan
    (range 0 (length plan)))
  
  ;; second pass: rename temp to final names
  (for-each
    (lambda (op idx)
      (let ([old-name (hash-ref op "old-filename")]
            [new-name (hash-ref op "new-filename")]
            [temp-name (string-append "TEMP_" (number->string idx) "_" old-name)])
        (displayln (string-append "  → " new-name))
        (rename-file temp-name new-name)))
    plan
    (range 0 (length plan)))
  
  (displayln "")
  (displayln "✅ rebalancing complete!")
  (displayln "🌾 newest=smallest, oldest=largest")
  (displayln "🌾 xzv prefix, working backwards from xzvsnm")
  (displayln "🌾 now == next + 1")
  (displayln ""))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ MAIN - orchestrate the whole rebalance                                  │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; this is where everything comes together! we:
;; 1. parse command line args
;; 2. find files
;; 3. parse them
;; 4. sort them
;; 5. generate new grainorders
;; 6. create the plan
;; 7. show the plan
;; 8. ask for confirmation
;; 9. execute!

(define (rebalance-grainorders! directory)
  ;; main entry point: rebalance all grainorder files in directory
  ;;
  ;; **input:** "/path/to/directory"
  ;; **effect:** renames all grainorder files based on timestamps
  
  ;; find all grainorder files (x*.md, excluding archives)
  (let ([all-files (list-files "x*.md")])
    ;; filter out archives (zxvsnm prefix)
    (let ([files (filter
                   (lambda (f) (not (string-starts-with? f "zxvsnm-")))
                   all-files)])
      
      (if (null? files)
          (begin
            (displayln "❌ no grainorder files found")
            (exit 1))
          
          ;; parse all filenames
          (let ([entries (filter identity (map parse-grainorder-filename files))])
            ;; validate all entries
            (for-each validate-file-entry! entries)
            
            ;; sort by timestamp (newest first)
            (let ([sorted (sort-file-entries-by-timestamp entries)])
              
              ;; generate new grainorders
              (let ([new-grainorders (generate-grainorder-sequence (length sorted))])
                
                ;; create rebalance plan
                (let ([plan (create-rebalance-plan sorted new-grainorders)])
                  ;; validate plan
                  (validate-rebalance-plan! plan)
                  
                  ;; show plan to user
                  (display-rebalance-plan plan)
                  
                  ;; ask for confirmation
                  (displayln (string-append "⚠️  this will rename " 
                                          (number->string (length plan)) 
                                          " files! continue? (y/n)"))
                  (let ([response (read-line)])
                    (if (equal? response "y")
                        ;; execute!
                        (execute-rebalance-plan! plan)
                        ;; cancelled
                        (begin
                          (displayln "")
                          (displayln "❌ rebalancing cancelled")
                          (displayln ""))))))))))))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ CLI ENTRY POINT                                                         │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; when run as a script, this is the entry point. we parse args and call
;; the main function.

(define (main args)
  ;; command-line entry point
  ;; 
  ;; **usage:** steel grainorder-rebalance.scm <directory>
  (if (< (length args) 2)
      (begin
        (displayln "❌ Usage: steel grainorder-rebalance.scm <directory>")
        (exit 1))
      (let ([directory (list-ref args 1)])
        (if (not (file-exists? directory))
            (begin
              (displayln (string-append "❌ directory not found: " directory))
              (exit 1))
            (rebalance-grainorders! directory)))))

;; run main if we're being executed (not just required)
(when (> (length (current-command-line-arguments)) 0)
  (main (current-command-line-arguments)))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ EXPORTS                                                                 │
;; └────────────────────────────────────────────────────────────────────────┘

(provide
  ;; core algorithm
  prev-grainorder
  
  ;; parsing
  parse-grainorder-filename
  
  ;; generation
  generate-grainorder-sequence
  
  ;; planning
  create-rebalance-plan
  sort-file-entries-by-timestamp
  
  ;; execution
  rebalance-grainorders!
  execute-rebalance-plan!
  display-rebalance-plan
  
  ;; main
  main)

