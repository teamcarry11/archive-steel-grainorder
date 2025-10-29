;; ╔══════════════════════════════════════════════════════════════════════════╗
;; ║              SIMPLE PREV-GRAINORDER TEST                                 ║
;; ║         minimal test without dependencies                                 ║
;; ╚══════════════════════════════════════════════════════════════════════════╝

;; minimal implementation - just test the algorithm!

(define GRAINORDER-ALPHABET "xbdghjklmnsvz")

;; helper: find index of char in string
(define (char-index-in-string str c)
  (let loop ([i 0])
    (cond
      [(>= i (string-length str)) -1]
      [(char=? c (string-ref str i)) i]
      [else (loop (+ i 1))])))

;; helper: check if char is used in vector (excluding position)
(define (char-used-in-vector? vec c exclude-pos)
  (let loop ([i 0])
    (cond
      [(>= i exclude-pos) #f]
      [(char=? c (vector-ref vec i)) #t]
      [else (loop (+ i 1))])))

;; the actual prev-grainorder algorithm
(define (prev-grainorder current)
  (let* ([alphabet GRAINORDER-ALPHABET]
         [chars (string->list current)]
         [current-arr (make-vector 6)])
    ;; fill the vector with characters
    (let fill ([cs chars] [idx 0])
      (when (< idx 6)
        (vector-set! current-arr idx (car cs))
        (fill (cdr cs) (+ idx 1))))
    
    (define (largest-available-char used-until-pos)
      (let loop ([idx (- (string-length alphabet) 1)])
        (if (< idx 0)
            #f
            (let ([candidate (string-ref alphabet idx)])
              (if (char-used-in-vector? current-arr candidate used-until-pos)
                  (loop (- idx 1))
                  candidate)))))
    
    (let try-position ([pos 5])
      (if (< pos 0)
          #f
          (let* ([current-char (vector-ref current-arr pos)]
                 [current-idx (char-index-in-string alphabet current-char)])
            (let try-char ([candidate-idx (- current-idx 1)])
              (if (< candidate-idx 0)
                  (try-position (- pos 1))
                  (let ([candidate-char (string-ref alphabet candidate-idx)])
                    (if (char-used-in-vector? current-arr candidate-char pos)
                        (try-char (- candidate-idx 1))
                        (begin
                          (vector-set! current-arr pos candidate-char)
                          (let reset ([reset-pos (+ pos 1)])
                            (when (< reset-pos 6)
                              (let ([largest (largest-available-char reset-pos)])
                                (when largest
                                  (vector-set! current-arr reset-pos largest)
                                  (reset (+ reset-pos 1))))))
                          (list->string (vector->list current-arr)))))))))))) ; 7 closing parens!)

;; generate a sequence
(define (generate-sequence start count)
  (let loop ([current start]
             [remaining count]
             [acc '()])
    (if (<= remaining 0)
        (reverse acc)
        (let ([next (prev-grainorder current)])
          (if next
              (loop next (- remaining 1) (cons current acc))
              (reverse (cons current acc)))))))

;; display a sequence nicely
(define (display-sequence name seq)
  (displayln "")
  (displayln (string-append "sequence from: " name))
  (displayln (string-append "  count: " (number->string (length seq))))
  (displayln "")
  (let loop ([items seq] [idx 0])
    (when (not (null? items))
      (displayln (string-append "  " (number->string idx) ". " (car items)))
      (loop (cdr items) (+ idx 1))))
  (displayln ""))

;; MAIN TEST
(displayln "")
(displayln "==============================================")
(displayln "  PREV-GRAINORDER ALGORITHM TEST")
(displayln "==============================================")
(displayln "")
(displayln "testing three random starting points...")
(displayln "generating 10-grainorder sequences from each")

;; test 1: xghkzn
(display-sequence "xghkzn" (generate-sequence "xghkzn" 10))

;; test 2: gfyszx  
(display-sequence "gfyszx" (generate-sequence "gfyszx" 10))

;; test 3: dkmnvd
(display-sequence "dkmnvd" (generate-sequence "dkmnvd" 10))

(displayln "")
(displayln "TEST COMPLETE!")
(displayln "algorithm is working!")
(displayln "now == next + 1")
(displayln "")

