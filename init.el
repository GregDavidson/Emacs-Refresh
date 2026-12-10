;;; -*- lexical-binding: t -*-

;; * Minimal init.el in user-emacs-directory

;; Normally loaded by emacs after the early-init phase.
;; Any error will cause this code to stop doing things!
;; Primarily used to load longer init.el files.

;; What order should these be in?
;; If the user want's refresh-init loaded after my-refresh-init
;; they can
;; - set no-refresh-init in my-early-init
;; - load refresh-init at the desired point within my-refresh-init

;; ** Repeated Bindings

;; In case early-init.el in user-emacs-directory
;; was wholly or partially suppressed!


;; ** Essential Filesystem Paths

;; *** Repeated defvar Bindings

;; If aready bound, defvar won't rebind them!

(defvar refresh-dir
  (refresh-truename "Emacs-Refresh/" user-emacs-directory)
  "required directory for emacs-refresh resources" )

(defvar user-refresh-dir
  (refresh-truename "user-refresh/" user-emacs-directory)
  "optional directory for user's customization files we have hooks for, plus whatever else they want to put there" )

(defvar refresh-early-init
  (refresh-truename "early-init.el" refresh-dir)
  "load this file as early as the user will allow us, if at all" )

(defvar refresh-init
  (refresh-truename "init.el" refresh-dir)
  "Our main customization code; load after early-init complete unless user declines" )

;; *** Init File Paths

(defvar user-refresh-init-first
  (refresh-truename "init-first.el" user-refresh-dir)
  "load asap (as soon as possible), if present" )

(defvar user-refresh-init-instead
  (refresh-truename "init.el" user-refresh-dir)
  "load this file instead of doing anything else, if present" )

;; this is used at the end of this file
(defvar user-refresh-init-main
  (refresh-truename "early-init-main.el" user-refresh-dir)
  "Main user customization code; load last if present" )

;; Ensure Early-Init Phase is Complete

(refresh-try-load refresh-early-init)

;; Proceed with regular init customizations

;; is this ASAP enough??
;; We don't allow it to displace early-init load!
(refresh-try-load user-refresh-init-first)

;; This would replace our current file!
(unless (refresh-try-load user-refresh-init-instead)

  (refresh-unless: no-refresh-init
   (load-file refresh-init) )

  ;; The user's main customization code
  (refresh-try-load user-refresh-init-main)

) ; (refresh-try-load user-refresh-init-instead)
