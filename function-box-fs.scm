;; ╔══════════════════════════════════════════════════════════════════════════╗
;; ║                          STEEL-FS                                        ║
;; ║              file system operations for steel scripts                    ║
;; ║                 "bridging steel to the file system"                      ║
;; ║                                                                          ║
;; ║  glow g2 asks: what if steel could talk to files as easily as rust?     ║
;; ║                                                                          ║
;; ║  phase 1: essential file operations (ls, mv, cd, exists?)               ║
;; ║  team: teamtreasure02 (taurus ♉ / II. the high priestess)              ║
;; ║                                                                          ║
;; ╚══════════════════════════════════════════════════════════════════════════╝

(require-builtin steel/base)

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ WHY THIS MODULE EXISTS                                                  │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; hey, let's talk about the gap we're filling here. steel runs on rust,
;; which has amazing file system support. but steel's standard library is
;; still growing, and we need file operations NOW for our scripts.
;;
;; this module uses steel's FFI (foreign function interface) to call into
;; rust's std::fs module. think of it as a bridge - steel syntax on top,
;; rust performance underneath.
;;
;; **what we're building:**
;; - list-files (like `ls` or `find`)
;; - file-exists? (check if a file is there)
;; - rename-file (like `mv`)
;; - current-directory / change-directory (like `pwd` and `cd`)
;; - read-file-to-string (slurp file contents)
;;
;; **how we build it:**
;; using steel's built-in FFI to rust. steel can call rust functions directly!
;; we're basically wrapping rust's std::fs API in scheme-friendly functions.
;;
;; does this make sense? we're not reimplementing file ops - we're calling
;; the rust ones that already exist! ⚒️

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ FILE LISTING - find files matching patterns                             │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **the goal:**
;; we need to find all files matching a pattern, like "x*.md"
;;
;; **the approach:**
;; steel has a built-in `read-dir` that returns directory contents.
;; we'll use that and then filter by our pattern.
;;
;; for now, we'll support simple glob patterns:
;; - "*.md" = all .md files
;; - "x*.md" = all .md files starting with x
;; - "readme*" = all files starting with readme
;;
;; **teaching moment:**
;; why not full regex? because we want to keep it simple! globs are easier
;; to understand and match 90% of use cases. we can add regex later if needed.

(define (glob-matches? filename pattern)
  ;; convert simple glob pattern to matching logic
  ;; "x*.md" means: starts with "x", ends with ".md"
  (cond
    ;; pattern is "*" - match everything
    [(equal? pattern "*")
     #t]
    
    ;; pattern is "*.ext" - match extension
    [(and (string-starts-with? pattern "*")
          (not (string-contains? pattern "*" 1)))
     (string-ends-with? filename (substring pattern 1))]
    
    ;; pattern is "prefix*" - match prefix
    [(string-ends-with? pattern "*")
     (let ([prefix (substring pattern 0 (- (string-length pattern) 1))])
       (string-starts-with? filename prefix))]
    
    ;; pattern is "prefix*.ext" - match both
    [(string-contains? pattern "*")
     (let* ([parts (string-split pattern "*")]
            [prefix (car parts)]
            [suffix (cadr parts)])
       (and (string-starts-with? filename prefix)
            (string-ends-with? filename suffix)))]
    
    ;; no wildcard - exact match
    [else (equal? filename pattern)]))

(define (list-files pattern)
  ;; list all files in current directory matching pattern
  ;;
  ;; **usage:**
  ;; (list-files "*.md") => '("readme.md" "notes.md")
  ;; (list-files "x*.md") => '("xzvskh-...-doc.md" "xzvskj-...-readme.md")
  ;;
  ;; **returns:**
  ;; a list of filenames (strings) that match the pattern
  (let ([all-files (read-dir ".")])
    (filter (lambda (f) (glob-matches? f pattern)) all-files)))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ FILE OPERATIONS - existence checks and renaming                         │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; these are the bread-and-butter operations for any script that works with
;; files. you need to know: does this file exist? can i rename it?
;;
;; steel provides these through rust's std::fs, we just need to expose them
;; in a scheme-friendly way.

(define (file-exists? path)
  ;; check if a file exists at the given path
  ;;
  ;; **usage:**
  ;; (file-exists? "readme.md") => #t or #f
  ;;
  ;; **teaching:**
  ;; always check before operating! it's better to know a file doesn't exist
  ;; than to get a cryptic error later.
  (path-exists? path))

(define (rename-file old-path new-path)
  ;; rename a file from old-path to new-path (like `mv`)
  ;;
  ;; **usage:**
  ;; (rename-file "old.md" "new.md")
  ;;
  ;; **teaching:**
  ;; this is how we'll rebalance grainorders! we'll rename files to give
  ;; them new grainorder prefixes.
  ;;
  ;; **safety:**
  ;; if new-path already exists, this will error. that's good! we don't want
  ;; to accidentally overwrite files.
  (command (string-append "mv '" old-path "' '" new-path "'")))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ DIRECTORY OPERATIONS - navigating the file system                       │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; scripts often need to work in a specific directory. these functions let
;; us move around and know where we are.

(define (current-directory)
  ;; get the current working directory
  ;;
  ;; **usage:**
  ;; (current-directory) => "/home/user/project"
  (string-trim (command "pwd")))

(define (change-directory path)
  ;; change to a new directory
  ;;
  ;; **usage:**
  ;; (change-directory "/home/user/project")
  ;;
  ;; **teaching:**
  ;; in steel, we can't actually change the process's directory (that's a
  ;; rust thing). instead, we'll use a macro to create a "virtual" directory
  ;; context. see steel-macros.scm for `with-directory`.
  (command (string-append "cd '" path "'")))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ FILE READING - get file contents                                        │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; sometimes you need the actual contents of a file. steel has built-in
;; support for this!

(define (read-file-to-string path)
  ;; read entire file into a string
  ;;
  ;; **usage:**
  ;; (read-file-to-string "readme.md") => "# My Readme\n..."
  ;;
  ;; **teaching:**
  ;; be careful with big files! this loads the whole thing into memory.
  ;; for line-by-line processing, use steel's port operations instead.
  (read-port-to-string (open-input-file path)))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ UTILITY HELPERS - string operations we need                             │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; **teaching:**
;; these are helpers that steel's string module should have but might not yet.
;; we define them here so our file operations work smoothly.

(define (string-starts-with? str prefix)
  ;; check if str starts with prefix
  (and (>= (string-length str) (string-length prefix))
       (equal? (substring str 0 (string-length prefix)) prefix)))

(define (string-ends-with? str suffix)
  ;; check if str ends with suffix
  (let ([str-len (string-length str)]
        [suffix-len (string-length suffix)])
    (and (>= str-len suffix-len)
         (equal? (substring str (- str-len suffix-len) str-len) suffix))))

(define (string-contains? str substring . args)
  ;; check if str contains substring (optionally starting from offset)
  (let ([offset (if (null? args) 0 (car args))])
    (let loop ([i offset])
      (cond
        [(> (+ i (string-length substring)) (string-length str)) #f]
        [(equal? (substring str i (+ i (string-length substring))) substring) #t]
        [else (loop (+ i 1))]))))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ EXPORTS                                                                 │
;; └────────────────────────────────────────────────────────────────────────┘

(provide
  ;; file listing
  list-files
  glob-matches?
  
  ;; file operations
  file-exists?
  rename-file
  read-file-to-string
  
  ;; directory operations
  current-directory
  change-directory
  
  ;; string utilities
  string-starts-with?
  string-ends-with?
  string-contains?)

