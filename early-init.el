;;; -*- lexical-binding: t -*-

;; * Minimal early-init.el in user-emacs-directory

;; Loads your user-refresh-early-init-first file, if present
;; Sets up our unpatented Easy Extension Mechanisms
;; Loads your user-refresh-early-init-last file, if present

;; Normally loaded by emacs early in its startup process.
;; Errors may cause this code to terminate early!!

;; ** Prioritize User Settings

;; lib version may have more features
(defun refresh-truename (filename directory-path)
  "realpath of filename under directory-path, no guarantee path exists!"
  (file-truename (expand-file-name filename directory-path)) )

(defvar user-refresh-dir
  (refresh-truename "user-refresh/" user-emacs-directory)
  "optional directory for user's customization files we have hooks for, plus whatever else they want to put there" )

(defvar user-refresh-early-init-first
  (refresh-truename "early-init-first.el" user-refresh-dir)
  "load asap (as soon as possible), if present" )

;; this would replace anything else we do!
(defvar user-refresh-early-init-instead
  (refresh-truename "early-init-instead.el" user-refresh-dir)
  "load this file instead of doing anything else" )

;; this is used at the end of this file
(defvar user-refresh-early-init-last
  (refresh-truename "early-init-last.el" user-refresh-dir)
  "load this file last if present" )

(defvar refresh-loaded
  '()
  "files so-far loaded by refresh-try-load" )

;; lib version may have more feature
;; currently doesn't handle load errors!!
(defun refresh-try-load (path)
  "load (and record and return path) of file at path unless path on
refresh-loaded list already (return member tail) or no loadable file at
path exists (return nil)"
  (cond ( (member path refresh-loaded) )
	( (not (file-attributes path)) nil )
	( t (load-file path)
	  (push path refresh-loaded)
	  path ) ) )

;; ASAP is NOW!
(refresh-try-load user-refresh-early-init-first)

(unless (refresh-try-load user-refresh-early-init-instead)

  ;; ** Emacs-Refresh early-init Emacs customizations
  
  (defvar refresh-dir
    (refresh-truename "Emacs-Refresh/" user-emacs-directory)
    "required directory for emacs-refresh resources" )

  (defvar refresh-early-init
    (refresh-truename "early-init.el" refresh-dir)
    "load this file as early as the user will allow us, if at all" )

  ;; should produce an error if this doesn't work!!
  (refresh-try-load refresh-early-init)
  
  ;; ** Load User's user-refresh-early-init-last, if present

  (refresh-try-load user-refresh-early-init-last)

) ; (unless (refresh-try-load user-refresh-early-init-instead)
