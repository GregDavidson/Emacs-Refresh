;;; -*- lexical-binding: t -*-

;; * File: Emacs-Refresh/early-init.el

;; Normally loaded by first of
;; - early-init.el in user-emacs-directory
;; - init.el in user-emacs-directory
;; - init.el in emacs-refresh directory
;; - maybe a user configuration file?
;; - otherwise, the user didn't want it loaded!

;; Make sure that
;; - our refresh library is loaded
;;   - MOVE the refresh-alist system there!!
;; - do other early customizations not suppressed!

;; Should we break this up or refactor the contents?

;; Keep this file short and sweet!  Anything that doesn't
;; need to be done in the early-init phase should instead
;; be put in one of the init.el files!

;; ** Repeated Bindings

;; In case early-init.el in user-emacs-directory
;; was wholly or partially suppressed!

;; *** Repeated defvar Bindings

;; If aready bound, defvar won't rebind them!

(defvar refresh-dir
  (refresh-truename "Emacs-Refresh/" user-emacs-directory)
  "required directory for emacs-refresh resources" )

(defvar refresh-loaded
  '()
  "files so-far loaded by refresh-try-load" )

;; *** Repeated function definitions

;; Normally would have already been defined by
;; early-init.el in the user-emacs-directory.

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

;; ** Emacs-Refresh Feature Control

;; Move to refresh library???
  
;; Most features are enabled by NOT including them at all here!
(defvar refresh-alist
  '()
  "Refresh-Feature-Symbol->Value Association List, values USUALLY booleans" )

;; Explicitly include or exclude boolean features like this:
;; - Improve these examples!!!
;; (push '(include-by-default . t) refresh-alist)
;; (push '(exclude-by-default . nil) refresh-alist)
;; Examples of non-boolean features
;; (push '(foreground-color . "#000000") refresh-alist)
;; (push '(background-color . "#ffffff") refresh-alist)
;; (push 'error error-message error-values... )

;; Test Emacs-Refresh with either
;; - the function refresh-feature?
;; - the macro refresh-unless:
;; instead of directly searching refresh-alist

;; lib version may have more features
(defun refresh-feature? (feature-name)
  "return the value associated with feature-name using eq in refresh-alist or nil if not found"
  (let ( (feature (assq feature-name refresh-alist)) )
    (and feature (cdr feature)) ) )

;; lib version may have more features
(defmacro refresh-unless: (feature-name . body)
  `(unless (or (refresh-feature? 'error) (refresh-feature? ',feature-name))
     ,@body ) )

;; Be sure to explore what features are in use
;; $ rg -t lisp "\(refresh-feature\?  *'"
;; $ rg -t lisp "\(refresh-unless: "

;; ** Ensure Emacs-Refresh Requirements Are Met

;; We shouldn't try to load our library or other customization code if
;; these requirements are not met!

(defvar refresh-minimum-emacs-version 31
  "minimum emacs major we're requiring for this profile" )

(when (< emacs-major-version refresh-minimum-emacs-version)
  (let ( (message "Emacs Refresh expected Emacs Version >= %s, you have version %s instead") )
    (push (list 'error message refresh-minimum-emacs-version emacs-major-version) refresh-alist)
    (error message refresh-minimum-emacs-version emacs-major-version ) ) )

;; Can't test for directory vs. file in an OS-independent way,
;; but testing for refresh-list-source indirectly tests for the existence
;; of directory refresh-dir
(unless (file-attributes refresh-lib-source)
  (let ( (message "Emacs Refresh missing required file %s") )
    (push (list 'error message path) refresh-alist)
    (error message path) ) )

;; ** Load Refresh Library

(refresh-unless:
 no-early-library
 (or (refresh-try-load refresh-lib-binary)
     (refresh-try-load refresh-lib-source) ) )

(defvar refresh-lib-source
  (refresh-truename "refresh-lib.el" refresh-dir)
  "required emacs-refresh library" )

(defvar refresh-lib-binary
  (refresh-truename "refresh-lib.elc" refresh-dir)
  "optional compiled emacs-refresh library" )

;; ** Startup speed, annoyance suppression

(refresh-unless: no-early-speedups
 (setq bedrock--initial-gc-threshold gc-cons-threshold)
 (setq gc-cons-threshold 10000000)
 (setq byte-compile-warnings '(not obsolete))
 (setq warning-suppress-log-types '((comp) (bytecomp)))
 (setq native-comp-async-report-warnings-errors 'silent)
 )

(refresh-unless: display-startup-echo-area-message
  ;; Silence stupid startup message
  (advice-add #'display-startup-echo-area-message :override #'ignore)
)

;; ** The main early-init customizations

;; Most of this was inspired by Emacs Bedrock
;; but we've added feature control around each feature.

;; *** Packages

(refresh-unless: no-use-package-always-ensure
  ;; Tell use-package to install if missing by default
  ;; Use `:ensure nil' in packages you *don't* want to install
  (setq use-package-always-ensure t)
  )

;; *** Smooth Resizing

(refresh-unless: no-smooth-resize
 ;; Setting *-resize-pixelwise to `t' lets frames/windows resize
 ;; smoothly at sub-character increments
 (setq frame-resize-pixelwise t)
 ;; (setq window-resize-pixelwise t)
)

(refresh-unless: tool-bar
 (when (fboundp 'tool-bar-mode) ; When in a GUI, disable tool bar;
   (tool-bar-mode -1))          ; all these tools are in the menu-bar anyway
)

;; *** Disabled Emacs-Bedrock Settings

;; Settings from Emacs-Bedrock early-init.el which I don't think
;; should be Emacs-Refresh defaults.  Users can put these settings
;; in My-Emacs/early-init.el if desired.

;; These settings apply to *all* frames.

;; You can turn off scroll bars by uncommenting these lines:
;; (push '(vertical-scroll-bars . nil) default-frame-alist)
;; (push '(horizontal-scroll-bars . nil) default-frame-alist)

;; (push '(ns-appearance . dark) default-frame-alist)
;; (push '(ns-transparent-titlebar . t) default-frame-alist)

;; Use these to turn off the OS window decoration
;; (push '(undecorated-round . t) default-frame-alist)
;; (push '(internal-border-width . 3) default-frame-alist)

;; These settings apply to the first frame created. The
;; (back|fore)ground-color settings need to live here so that a
;; theme's background color applies correctly to subsequent frames.
;; (setq initial-frame-alist '((fullscreen . maximized)
;;                             ;; Setting the face in here prevents flashes of
;;                             ;; color as the theme gets activated
;;                             (background-color . "#000000")
;;                             (foreground-color . "#ffffff")))

;; (push '(fullscreen . maximized) initial-frame-alist)

;; *** Early setting of foreground and background colors

;; Hooks so users can put something like
;; (push '(foreground-color . "#000000") refresh-alist)
;; (push '(background-color . "#ffffff") refresh-alist)
;; in their My-Emacs/early-init.el file.

;; Setting the face in here prevents flashes of
;; color as the theme gets activated
(let ( (foreground-color (refresh-feature? 'foreground-color)) )
  (when foreground-color
    (push (cons ('foreground-color foreground-color)) initial-frame-alist) ) )
	
(let ( (background-color (refresh-feature? 'background-color)) )
  (when background-color
    (push (cons ('background-color background-color)) initial-frame-alist) ) )
	
(refresh-unless: no-custom.el
  (setq custom-file (concat user-emacs-directory "custom.el"))
)

;; ** Emacs Customization Settings File

;; Settings created by Emacs' Customization System should have their own file!
;; Without this, they'll be dumped into the bottom of init.el!

(defvar refresh-customization-file
  (refresh-truename "custom.el" user-emacs-directory)
  "alternative place for emacs customizations instead of init.el" )

(refresh-unless: no-custom-file
 ;; consider using defvar here instead of setq
 (setq custom-file refresh-customization-file)
)
