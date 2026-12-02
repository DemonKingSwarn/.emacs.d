;;; early-init.el --- Startup and frame defaults -*- lexical-binding: t; -*-

(setq package-enable-at-startup nil
      gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 0.6
      ;; Keep asynchronous compiler diagnostics in *Warnings*.
      native-comp-async-report-warnings-errors 'silent
      frame-inhibit-implied-resize t
      frame-resize-pixelwise t
      inhibit-startup-screen t
      initial-scratch-message nil)

(defun swarn/restore-gc-settings ()
  "Resume normal garbage collection after startup."
  (setq gc-cons-threshold (* 16 1024 1024)
        gc-cons-percentage 0.1))

(add-hook 'after-init-hook #'swarn/restore-gc-settings)

(dolist (parameter '((menu-bar-lines . 0)
                     (tool-bar-lines . 0)
                     (vertical-scroll-bars . nil)
                     (undecorated-round . t)
                     (alpha-background . 95)))
  (add-to-list 'default-frame-alist parameter))

(menu-bar-mode -1)
(tooltip-mode -1)
(set-language-environment "UTF-8")

(let ((family "Helix Mono"))
  (set-face-attribute 'default nil :family family :height 180)
  (set-face-attribute 'fixed-pitch nil :family family)
  (set-face-attribute 'variable-pitch nil :family family))

;;; early-init.el ends here
