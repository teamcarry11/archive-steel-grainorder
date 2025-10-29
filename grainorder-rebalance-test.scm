;; ╔══════════════════════════════════════════════════════════════════════════╗
;; ║                  GRAINORDER REBALANCE TESTS                              ║
;; ║            test suite for prev-grainorder algorithm                      ║
;; ║                 "tests are executable documentation"                     ║
;; ║                                                                          ║
;; ║  glow g2 asks: how do we KNOW our algorithm works correctly?            ║
;; ║                                                                          ║
;; ║  phase 1: prev-grainorder sequence generation tests                     ║
;; ║  team: teamtreasure02 (taurus ♉ / II. the high priestess)              ║
;; ║                                                                          ║
;; ╚══════════════════════════════════════════════════════════════════════════╝

(require "grainorder-rebalance.scm")
(require "grainorder-specs.scm")
(require-builtin steel/base)

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ WHY TESTS EXIST                                                         │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; hey, let's talk about why we test from first principles.
;;
;; the `prev-grainorder` algorithm is COMPLEX. it's like counting backwards
;; in base-13 with unique digits. it has carry logic, reset logic, character
;; index searching... lots of places where bugs could hide!
;;
;; how do we know it works? we TEST it!
;;
;; **what tests give us:**
;; 1. **confidence**: we know the algorithm works correctly
;; 2. **documentation**: tests SHOW how the function should behave
;; 3. **safety net**: if we change the code, tests catch regressions
;; 4. **design feedback**: if it's hard to test, it's probably poorly designed
;;
;; **our testing strategy:**
;; - start from known grainorders
;; - generate sequences of 10 smaller grainorders
;; - validate each one is:
;;   - a valid grainorder (6 chars, unique, in alphabet)
;;   - actually SMALLER than the previous one
;;   - unique in the sequence (no duplicates)
;;
;; does this make sense? tests teach us what the code does! 🦀

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ TEST INFRASTRUCTURE - simple assertion framework                        │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; we need a way to assert that things are true. if they're not, we want
;; a clear error message.

(define test-count 0)
(define test-passed 0)
(define test-failed 0)

(define (assert condition message)
  ;; assert that condition is true, or error with message
  (set! test-count (+ test-count 1))
  (if condition
      (begin
        (set! test-passed (+ test-passed 1))
        (displayln (string-append "  ✓ " message)))
      (begin
        (set! test-failed (+ test-failed 1))
        (displayln (string-append "  ✗ FAILED: " message))
        (error (string-append "assertion failed: " message)))))

(define (assert-equal expected actual message)
  ;; assert that expected equals actual
  (assert (equal? expected actual)
          (string-append message " (expected: " 
                        (to-string expected) 
                        ", got: " 
                        (to-string actual) 
                        ")")))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ GRAINORDER COMPARISON - is one smaller than another?                    │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; we need to know if one grainorder is "smaller" than another. what does
;; that mean?
;;
;; grainorders are compared ALPHABETICALLY (like strings). so:
;; - "xbdghj" < "xbdghk" (because 'j' comes before 'k' in alphabet)
;; - "xbdghj" < "xzvsnm" (because comparing left-to-right, 'b' < 'z')
;;
;; steel has `string<?` for this!

(define (grainorder-less-than? a b)
  ;; check if grainorder a is alphabetically smaller than b
  ;;
  ;; **examples:**
  ;; (grainorder-less-than? "xbdghj" "xbdghk") => #t
  ;; (grainorder-less-than? "xzvsnm" "xbdghj") => #f
  (string<? a b))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ SEQUENCE GENERATION - create a sequence of smaller grainorders          │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; this is the function we're TESTING. it generates N grainorders by
;; calling prev-grainorder repeatedly.

(define (generate-sequence start count)
  ;; generate COUNT grainorders starting from START, working backwards
  ;;
  ;; **input:** "xzvsnm" 3
  ;; **output:** '("xzvsnm" "xzvsnl" "xzvsnk")
  ;;
  ;; **returns:** list of grainorder strings, or #f if we run out
  (let loop ([current start]
             [remaining count]
             [acc '()])
    (if (<= remaining 0)
        (reverse acc)
        (let ([next (prev-grainorder current)])
          (if next
              (loop next (- remaining 1) (cons current acc))
              ;; couldn't generate enough - return what we have
              (reverse (cons current acc)))))))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ SEQUENCE VALIDATION - check if a sequence is valid                      │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; once we have a sequence, we need to validate it. each grainorder should:
;; 1. be a valid grainorder
;; 2. be smaller than the previous one
;; 3. be unique (no duplicates)

(define (validate-sequence sequence start-name)
  ;; validate that a sequence is a valid decreasing sequence of grainorders
  ;;
  ;; **checks:**
  ;; - all elements are valid grainorders
  ;; - each element is smaller than the previous
  ;; - no duplicates in the sequence
  
  (displayln "")
  (displayln (string-append "testing sequence from: " start-name))
  (displayln (string-append "  start: " (car sequence)))
  (displayln (string-append "  count: " (number->string (length sequence))))
  
  ;; check 1: all are valid grainorders
  (for-each
    (lambda (go idx)
      (assert (valid-grainorder-string? go)
              (string-append "grainorder #" 
                           (number->string idx) 
                           " is valid: " 
                           go)))
    sequence
    (range 0 (length sequence)))
  
  ;; check 2: each is smaller than previous
  (let check-decreasing ([lst sequence]
                         [idx 1])
    (when (not (null? (cdr lst)))
      (let ([current (car lst)]
            [next (cadr lst)])
        (assert (grainorder-less-than? next current)
                (string-append "grainorder #" 
                             (number->string idx) 
                             " is smaller: " 
                             next 
                             " < " 
                             current))
        (check-decreasing (cdr lst) (+ idx 1)))))
  
  ;; check 3: no duplicates
  (define (has-duplicates? lst)
    (cond
      [(null? lst) #f]
      [(member (car lst) (cdr lst)) #t]
      [else (has-duplicates? (cdr lst))]))
  
  (assert (not (has-duplicates? sequence))
          "sequence has no duplicates")
  
  ;; display the sequence for visual inspection
  (displayln "")
  (displayln "  sequence (newest → oldest):")
  (for-each
    (lambda (go idx)
      (displayln (string-append "    " 
                               (number->string idx) 
                               ". " 
                               go)))
    sequence
    (range 0 (length sequence)))
  
  (displayln ""))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ TEST CASES - the actual tests!                                          │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; here's where we define the actual test cases. we're testing three
;; random starting grainorders to make sure the algorithm works across
;; different parts of the grainorder space.

(define (run-tests)
  ;; main test runner
  (displayln "")
  (displayln "╔════════════════════════════════════════════════╗")
  (displayln "║  GRAINORDER REBALANCE TESTS 🧪                 ║")
  (displayln "╚════════════════════════════════════════════════╝")
  (displayln "")
  (displayln "testing prev-grainorder algorithm...")
  (displayln "generating sequences of 10 smaller grainorders")
  (displayln "")
  
  ;; test case 1: xghkzn
  (let ([seq1 (generate-sequence "xghkzn" 10)])
    (validate-sequence seq1 "xghkzn"))
  
  ;; test case 2: gfyszx
  (let ([seq2 (generate-sequence "gfyszx" 10)])
    (validate-sequence seq2 "gfyszx"))
  
  ;; test case 3: dkmnvd
  (let ([seq3 (generate-sequence "dkmnvd" 10)])
    (validate-sequence seq3 "dkmnvd"))
  
  ;; summary
  (displayln "")
  (displayln "╔════════════════════════════════════════════════╗")
  (displayln "║  TEST SUMMARY                                  ║")
  (displayln "╚════════════════════════════════════════════════╝")
  (displayln "")
  (displayln (string-append "  total tests: " (number->string test-count)))
  (displayln (string-append "  passed: ✓ " (number->string test-passed)))
  (displayln (string-append "  failed: ✗ " (number->string test-failed)))
  (displayln "")
  
  (if (= test-failed 0)
      (begin
        (displayln "🎉 ALL TESTS PASSED!")
        (displayln "🦀 prev-grainorder algorithm is working correctly!")
        (displayln "🌾 now == next + 1")
        (displayln ""))
      (begin
        (displayln "❌ SOME TESTS FAILED")
        (displayln "")
        (error "test suite failed"))))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ EDGE CASE TESTS - testing boundary conditions                           │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; good tests don't just check "happy path" - they check edge cases!
;; what happens when we're near the boundaries?

(define (run-edge-case-tests)
  ;; test edge cases and boundary conditions
  (displayln "")
  (displayln "╔════════════════════════════════════════════════╗")
  (displayln "║  EDGE CASE TESTS 🔬                            ║")
  (displayln "╚════════════════════════════════════════════════╝")
  (displayln "")
  
  ;; edge case 1: starting from maximum (xzvsnm)
  (displayln "edge case 1: starting from maximum (xzvsnm)")
  (let ([next (prev-grainorder "xzvsnm")])
    (assert next "can decrement from xzvsnm")
    (assert (valid-grainorder-string? next) "result is valid grainorder")
    (assert (grainorder-less-than? next "xzvsnm") "result is smaller than xzvsnm")
    (displayln (string-append "  xzvsnm → " next " ✓")))
  
  (displayln "")
  
  ;; edge case 2: what about a very small grainorder?
  (displayln "edge case 2: testing small grainorders")
  (let ([next (prev-grainorder "xbdghk")])
    (assert next "can decrement from xbdghk")
    (assert (valid-grainorder-string? next) "result is valid grainorder")
    (assert (grainorder-less-than? next "xbdghk") "result is smaller than xbdghk")
    (displayln (string-append "  xbdghk → " next " ✓")))
  
  (displayln "")
  
  ;; edge case 3: test that invalid input is rejected
  (displayln "edge case 3: invalid input handling")
  (let ([result (prev-grainorder "invalid")])
    (assert (not result) "invalid grainorder returns #f")
    (displayln "  invalid input correctly rejected ✓"))
  
  (displayln ""))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ MAIN TEST RUNNER                                                        │
;; └────────────────────────────────────────────────────────────────────────┘

(define (main args)
  ;; run all tests
  (run-tests)
  (run-edge-case-tests)
  
  ;; success!
  (displayln "")
  (displayln "✨ ALL TESTS COMPLETED SUCCESSFULLY! ✨")
  (displayln ""))

;; run tests when executed
(when (> (length (current-command-line-arguments)) 0)
  (main (current-command-line-arguments)))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ EXPORTS                                                                 │
;; └────────────────────────────────────────────────────────────────────────┘

(provide
  ;; test infrastructure
  assert
  assert-equal
  
  ;; sequence operations
  generate-sequence
  validate-sequence
  grainorder-less-than?
  
  ;; test runners
  run-tests
  run-edge-case-tests
  main)

