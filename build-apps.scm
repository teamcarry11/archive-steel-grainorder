#!/usr/bin/env steel
;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ build-apps.scm - Build all Grain Network applications                  │
;; └────────────────────────────────────────────────────────────────────────┘
;;
;; hey! this script builds all your grain network apps!
;; it copies source files, deps, and readmes into a build directory
;; so you can distribute them easily! ⚒️
;;
;; what it does:
;; 1. creates build directories (like preparing your workspace!)
;; 2. copies source files (the actual code!)
;; 3. copies dependencies (what the code needs!)
;; 4. copies readmes (documentation!)
;; 5. builds everything in one go!
;;
;; ported from babashka to steel with love 🌾

(require "function-box-fs.scm")
(require-builtin steel/base)

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ CONFIGURATION - where things live!                                     │
;; └────────────────────────────────────────────────────────────────────────┘

(define APPS-DIR "apps")
(define BUILD-DIR "build")
(define CORE-DIR "core")

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ FILE OPERATIONS - copying files around!                                │
;; └────────────────────────────────────────────────────────────────────────┘

(define (create-directory! path)
  ;; create a directory (and all parent directories if needed!)
  ;; like mkdir -p in bash!
  (displayln (string-append "📁 Creating directory: " path))
  (steel-fs/create-dirs! path))

(define (copy-file! from to)
  ;; copy one file to another location
  ;; simple and direct!
  (when (steel-fs/exists? from)
    (displayln (string-append "  📄 Copying: " from " → " to))
    (steel-fs/copy! from to)))

(define (copy-tree! from to)
  ;; copy an entire directory tree
  ;; like cp -r in bash!
  (when (steel-fs/exists? from)
    (displayln (string-append "  📂 Copying tree: " from " → " to))
    (steel-fs/copy-tree! from to)))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ APP BUILDING - build a single app!                                     │
;; └────────────────────────────────────────────────────────────────────────┘

(define (build-app! app-name)
  ;; build a single grain network application
  ;; copies source, deps, and readme into build directory
  
  (displayln "")
  (displayln (string-append "⚒️  Building " app-name "..."))
  
  (let* ([app-path (string-append APPS-DIR "/" app-name)]
         [build-path (string-append BUILD-DIR "/" app-name)]
         [src-from (string-append app-path "/src")]
         [src-to (string-append build-path "/src")]
         [deps-from (string-append app-path "/deps.edn")]
         [deps-to (string-append build-path "/deps.edn")]
         [readme-from (string-append app-path "/README.md")]
         [readme-to (string-append build-path "/README.md")])
    
    ;; create the build directory for this app
    (create-directory! build-path)
    
    ;; copy source files (the actual code!)
    (copy-tree! src-from src-to)
    
    ;; copy dependencies file (what libraries we need!)
    (copy-file! deps-from deps-to)
    
    ;; copy readme (documentation for users!)
    (copy-file! readme-from readme-to)
    
    (displayln (string-append "✅ " app-name " built successfully!"))))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ CORE LIBRARY - build the shared core!                                  │
;; └────────────────────────────────────────────────────────────────────────┘

(define (build-core!)
  ;; build the core library that all apps share
  ;; this is the foundation that everything builds on!
  
  (displayln "")
  (displayln "⚒️  Building core library...")
  
  (let ([core-build (string-append BUILD-DIR "/" CORE-DIR)]
        [src-from (string-append CORE-DIR "/src")]
        [src-to (string-append BUILD-DIR "/" CORE-DIR "/src")]
        [deps-from (string-append CORE-DIR "/deps.edn")]
        [deps-to (string-append BUILD-DIR "/" CORE-DIR "/deps.edn")]
        [readme-from (string-append CORE-DIR "/README.md")]
        [readme-to (string-append BUILD-DIR "/" CORE-DIR "/README.md")])
    
    ;; create core build directory
    (create-directory! core-build)
    
    ;; copy core source
    (copy-tree! src-from src-to)
    
    ;; copy core deps
    (copy-file! deps-from deps-to)
    
    ;; copy core readme
    (copy-file! readme-from readme-to)
    
    (displayln "✅ Core library built successfully!")))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ BUILD ALL - the main function!                                         │
;; └────────────────────────────────────────────────────────────────────────┘

(define (build-all-apps!)
  ;; build ALL grain network applications!
  ;; this is the main entry point!
  
  (displayln "🌾 Building all Grain Network applications...")
  (displayln "")
  
  ;; create the main build directory
  (create-directory! BUILD-DIR)
  
  ;; get all app directories
  (when (steel-fs/exists? APPS-DIR)
    (let ([app-dirs (steel-fs/list-dir APPS-DIR)])
      ;; build each app
      (for-each
        (lambda (app-name)
          (let ([app-path (string-append APPS-DIR "/" app-name)])
            (when (steel-fs/directory? app-path)
              (build-app! app-name))))
        app-dirs)))
  
  ;; build the core library
  (build-core!)
  
  (displayln "")
  (displayln "🎉 All applications built successfully!")
  (displayln (string-append "📦 Build output: " BUILD-DIR))
  (displayln "")
  (displayln "now == next + 1 🌾"))

;; ┌────────────────────────────────────────────────────────────────────────┐
;; │ MAIN - run when script is executed!                                    │
;; └────────────────────────────────────────────────────────────────────────┘

;; run the build!
(build-all-apps!)

