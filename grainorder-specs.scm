;; ╔══════════════════════════════════════════════════════════════════════════╗
;; ║                       GRAINORDER SPECS                                   ║
;; ║              data validation specs for grainorder system                 ║
;; ║              "shapes that teach what data means"                         ║
;; ║                                                                          ║
;; ║  glow g2 asks: what if every piece of data could validate itself?       ║
;; ║                                                                          ║
;; ║  phase 1: core specs (grainorder, file-entry, rebalance-plan)          ║
;; ║  team: teamtreasure02 (taurus ♉ / II. the high priestess)              ║
;; ║                                                                          ║
;; ╚══════════════════════════════════════════════════════════════════════════╝

(require "grain-specs.scm")
(require-builtin steel/base)

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ WHY THIS MODULE EXISTS                                                  │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; hey, let's talk about data validation from first principles.
;;
;; when you're writing a script that renames files, you're dealing with
;; important data: grainorders, timestamps, filenames. what if that data
;; is malformed? what if a grainorder has the wrong length, or uses invalid
;; characters?
;;
;; without validation, you'd get cryptic errors later: "file not found",
;; "invalid regex", "string index out of bounds". these errors don't teach
;; you WHAT went wrong or WHERE.
;;
;; **specs solve this!**
;;
;; a spec is a description of what valid data looks like. when data fails
;; validation, the spec tells you exactly what's wrong and why.
;;
;; **this module defines specs for:**
;; - grainorder: the 6-character ordering code
;; - timestamp: the numeric timestamp (YYYYMMDDHHmm)
;; - file-entry: a hash with filename, timestamp, grainorder
;; - rebalance-plan: a list of rename operations
;;
;; does this make sense? we're teaching the data to check itself! 🦀

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ GRAINORDER ALPHABET - the 13 consonants                                 │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; grainorders use a specific alphabet: xbdghjklmnsvz (13 consonants)
;; why these? because they're visually distinct, easy to type, and avoid
;; vowels (which could accidentally spell words).
;;
;; this constant will be used throughout the rebalance logic.

(define GRAINORDER-ALPHABET "xbdghjklmnsvz")
(define GRAINORDER-LENGTH 6)
(define GRAINORDER-MAX-CODES 1235520) ;; 13 * 12 * 11 * 10 * 9 * 8

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ HELPER PREDICATES - building blocks for specs                           │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; before we write specs, we need predicates (functions that return #t or #f).
;; these are the building blocks we'll compose into larger validations.

(define (char-in-alphabet? c alphabet)
  ;; check if character c is in the alphabet string
  (let loop ([i 0])
    (cond
      [(>= i (string-length alphabet)) #f]
      [(char=? c (string-ref alphabet i)) #t]
      [else (loop (+ i 1))])))

(define (all-chars-in-alphabet? str alphabet)
  ;; check if all characters in str are in alphabet
  (let ([chars (string->list str)])
    (andmap (lambda (c) (char-in-alphabet? c alphabet)) chars)))

(define (all-unique-chars? str)
  ;; check if all characters in str are unique (no duplicates)
  (let ([chars (string->list str)])
    (define (has-duplicates? lst)
      (cond
        [(null? lst) #f]
        [(member (car lst) (cdr lst)) #t]
        [else (has-duplicates? (cdr lst))]))
    (not (has-duplicates? chars))))

(define (valid-grainorder-string? str)
  ;; check if string is a valid grainorder
  ;;
  ;; **rules:**
  ;; 1. must be exactly 6 characters
  ;; 2. all characters must be from GRAINORDER-ALPHABET
  ;; 3. all characters must be unique (no repeats)
  ;;
  ;; **examples:**
  ;; "xzvskh" => #t (valid!)
  ;; "xzvskk" => #f (duplicate 'k')
  ;; "xzvsk" => #f (too short)
  ;; "xzvskt" => #f ('t' not in alphabet)
  (and (string? str)
       (= (string-length str) GRAINORDER-LENGTH)
       (all-chars-in-alphabet? str GRAINORDER-ALPHABET)
       (all-unique-chars? str)))

(define (valid-timestamp? ts)
  ;; check if timestamp is valid numeric format
  ;;
  ;; **format:** YYYYMMDDHHmm (12 digits)
  ;; **example:** 120251029  0810 => 1202510290810
  ;;
  ;; **rules:**
  ;; 1. must be a string of exactly 12 digits
  ;; 2. all characters must be numeric
  (and (string? ts)
       (= (string-length ts) 12)
       (andmap char-numeric? (string->list ts))))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ GRAINORDER SPEC - validate grainorder strings                           │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; this is where we turn our predicate into a spec. the spec adds:
;; - a descriptive name
;; - helpful error messages
;; - composability (specs can use other specs)

(define grainorder-spec
  (make-spec
    'grainorder
    valid-grainorder-string?
    (lambda (x)
      (cond
        [(not (string? x))
         "grainorder must be a string"]
        [(not (= (string-length x) GRAINORDER-LENGTH))
         (string-append "grainorder must be exactly " 
                       (number->string GRAINORDER-LENGTH) 
                       " characters, got " 
                       (number->string (string-length x)))]
        [(not (all-chars-in-alphabet? x GRAINORDER-ALPHABET))
         (string-append "grainorder contains invalid characters. "
                       "must use only: " GRAINORDER-ALPHABET)]
        [(not (all-unique-chars? x))
         "grainorder must have unique characters (no duplicates)"]
        [else "grainorder is invalid"]))))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ TIMESTAMP SPEC - validate timestamp strings                             │
;; └────────────────────────────────────────────────────────────────────────┘

(define timestamp-spec
  (make-spec
    'timestamp
    valid-timestamp?
    (lambda (x)
      (cond
        [(not (string? x))
         "timestamp must be a string"]
        [(not (= (string-length x) 12))
         (string-append "timestamp must be 12 digits (YYYYMMDDHHmm), got " 
                       (number->string (string-length x)))]
        [(not (andmap char-numeric? (string->list x)))
         "timestamp must contain only digits"]
        [else "timestamp is invalid"]))))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ FILE-ENTRY SPEC - validate parsed filename data                         │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; when we parse a filename like "xzvskh-12025-10-29--0810-pdt--doc.md",
;; we extract it into a hash with keys:
;;   - "filename" (the full filename)
;;   - "grainorder" (the 6-char prefix)
;;   - "timestamp" (the numeric timestamp)
;;   - "rest" (everything after the grainorder)
;;
;; this spec validates that structure!

(define (valid-file-entry? entry)
  ;; check if entry is a valid file-entry hash
  (and (hash? entry)
       (hash-has-key? entry "filename")
       (hash-has-key? entry "grainorder")
       (hash-has-key? entry "timestamp")
       (hash-has-key? entry "rest")
       (string? (hash-ref entry "filename"))
       (valid-grainorder-string? (hash-ref entry "grainorder"))
       (valid-timestamp? (hash-ref entry "timestamp"))
       (string? (hash-ref entry "rest"))))

(define file-entry-spec
  (make-spec
    'file-entry
    valid-file-entry?
    (lambda (x)
      (cond
        [(not (hash? x))
         "file-entry must be a hash"]
        [(not (hash-has-key? x "filename"))
         "file-entry missing 'filename' key"]
        [(not (hash-has-key? x "grainorder"))
         "file-entry missing 'grainorder' key"]
        [(not (hash-has-key? x "timestamp"))
         "file-entry missing 'timestamp' key"]
        [(not (hash-has-key? x "rest"))
         "file-entry missing 'rest' key"]
        [(not (valid-grainorder-string? (hash-ref x "grainorder")))
         "file-entry has invalid grainorder"]
        [(not (valid-timestamp? (hash-ref x "timestamp")))
         "file-entry has invalid timestamp"]
        [else "file-entry is invalid"]))))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ RENAME-OPERATION SPEC - validate rename operations                      │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; when we rebalance, we create a plan: a list of rename operations.
;; each operation is a hash with:
;;   - "old-filename" (current name)
;;   - "new-filename" (target name)
;;   - "old-grainorder" (current grainorder)
;;   - "new-grainorder" (target grainorder)
;;
;; this spec validates that structure!

(define (valid-rename-operation? op)
  ;; check if op is a valid rename operation
  (and (hash? op)
       (hash-has-key? op "old-filename")
       (hash-has-key? op "new-filename")
       (hash-has-key? op "old-grainorder")
       (hash-has-key? op "new-grainorder")
       (string? (hash-ref op "old-filename"))
       (string? (hash-ref op "new-filename"))
       (valid-grainorder-string? (hash-ref op "old-grainorder"))
       (valid-grainorder-string? (hash-ref op "new-grainorder"))))

(define rename-operation-spec
  (make-spec
    'rename-operation
    valid-rename-operation?
    (lambda (x)
      (cond
        [(not (hash? x))
         "rename-operation must be a hash"]
        [(not (hash-has-key? x "old-filename"))
         "rename-operation missing 'old-filename' key"]
        [(not (hash-has-key? x "new-filename"))
         "rename-operation missing 'new-filename' key"]
        [(not (hash-has-key? x "old-grainorder"))
         "rename-operation missing 'old-grainorder' key"]
        [(not (hash-has-key? x "new-grainorder"))
         "rename-operation missing 'new-grainorder' key"]
        [else "rename-operation is invalid"]))))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ REBALANCE-PLAN SPEC - validate the complete plan                        │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; the rebalance plan is just a list of rename operations. but we want to
;; validate:
;; 1. it's actually a list
;; 2. all elements are valid rename operations
;; 3. the list is not empty (nothing to do!)

(define (valid-rebalance-plan? plan)
  ;; check if plan is a valid list of rename operations
  (and (list? plan)
       (not (null? plan))
       (andmap valid-rename-operation? plan)))

(define rebalance-plan-spec
  (make-spec
    'rebalance-plan
    valid-rebalance-plan?
    (lambda (x)
      (cond
        [(not (list? x))
         "rebalance-plan must be a list"]
        [(null? x)
         "rebalance-plan cannot be empty"]
        [(not (andmap valid-rename-operation? x))
         "rebalance-plan contains invalid rename operations"]
        [else "rebalance-plan is invalid"]))))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ VALIDATION HELPERS - convenient wrappers                                │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; these are shortcuts for common validation patterns. they make your code
;; more readable and provide better error messages.

(define (validate-grainorder! go)
  ;; validate and return grainorder, or error
  (validate! grainorder-spec go))

(define (validate-timestamp! ts)
  ;; validate and return timestamp, or error
  (validate! timestamp-spec ts))

(define (validate-file-entry! entry)
  ;; validate and return file-entry, or error
  (validate! file-entry-spec entry))

(define (validate-rename-operation! op)
  ;; validate and return rename operation, or error
  (validate! rename-operation-spec op))

(define (validate-rebalance-plan! plan)
  ;; validate and return rebalance plan, or error
  (validate! rebalance-plan-spec plan))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ EXPORTS                                                                 │
;; └────────────────────────────────────────────────────────────────────────┘

(provide
  ;; constants
  GRAINORDER-ALPHABET
  GRAINORDER-LENGTH
  GRAINORDER-MAX-CODES
  
  ;; predicates
  valid-grainorder-string?
  valid-timestamp?
  valid-file-entry?
  valid-rename-operation?
  valid-rebalance-plan?
  
  ;; specs
  grainorder-spec
  timestamp-spec
  file-entry-spec
  rename-operation-spec
  rebalance-plan-spec
  
  ;; validation helpers
  validate-grainorder!
  validate-timestamp!
  validate-file-entry!
  validate-rename-operation!
  validate-rebalance-plan!)

