;;; init.el --- Emacs configuration -*- lexical-binding: t; -*-

;; Workflow adapted from https://github.com/71zenith/emacs.

(require 'package)
(require 'use-package)

(setq package-archives '(("gnu" . "https://elpa.gnu.org/packages/")
                         ("nongnu" . "https://elpa.nongnu.org/nongnu/")
                         ("melpa" . "https://melpa.org/packages/"))
      custom-file (locate-user-emacs-file "var/custom.el"))

(package-initialize)
(make-directory (file-name-directory custom-file) t)
(load custom-file 'noerror 'nomessage)

(use-package no-littering
  :ensure t
  :demand t
  :config (no-littering-theme-backups))

;;; Editing and navigation

(use-package undo-fu :ensure t :defer t)
(use-package undo-fu-session
  :ensure t
  :hook (after-init . undo-fu-session-global-mode))

(use-package evil
  :ensure t
  :init
  (setq evil-want-keybinding nil
        evil-want-C-u-scroll t
        evil-want-C-i-jump t
        evil-undo-system 'undo-fu)
  :hook (after-init . evil-mode))

(use-package evil-collection
  :ensure t
  :after evil
  :config (evil-collection-init))

(use-package evil-surround
  :ensure t
  :hook (after-init . global-evil-surround-mode))

(use-package evil-commentary
  :ensure t
  :hook (after-init . evil-commentary-mode))

(use-package general
  :ensure t
  :after evil
  :config
  (general-create-definer swarn/leader
    :states '(normal visual insert emacs)
    :keymaps 'override
    :prefix "SPC"
    :global-prefix "C-SPC")
  (swarn/leader
    "x" #'execute-extended-command
    ":" #'eval-expression
    "r" #'restart-emacs
    "q" #'save-buffers-kill-terminal
    "i" '((lambda () (interactive) (find-file user-init-file))
          :which-key "Open init file")
    "b" '(:ignore t :which-key "Buffer")
    "b b" #'consult-buffer
    "b d" #'kill-current-buffer
    "b n" #'next-buffer
    "b p" #'previous-buffer
    "w" '(:ignore t :which-key "Window")
    "w c" #'delete-window
    "w v" #'evil-window-vsplit
    "w s" #'evil-window-split
    "w n" #'evil-window-next
    "w p" #'evil-window-prev
    "h" '(:ignore t :which-key "Help")
    "h f" #'helpful-callable
    "h k" #'helpful-key
    "h o" #'helpful-symbol
    "f" '(:ignore t :which-key "File")
    "f f" #'find-file
    "f s" #'save-buffer
    "f g" #'consult-find
    "f G" #'consult-ripgrep
    "f r" #'consult-recent-file
    "f p" #'project-find-file
    "f P" #'project-switch-project
    "f d" #'dired
    "e" #'eshell
    "g" #'magit-status
    "l" '(:ignore t :which-key "Language server")
    "l f" #'eglot-format-buffer
    "l r" #'eglot-rename
    "l a" #'eglot-code-actions
    "l d" #'eglot-find-declaration
    "l i" #'eglot-find-implementation
    "l D" #'eglot-find-typeDefinition
    "l m" #'consult-flymake
    "l h" #'eldoc-box-help-at-point
	"m" '(:ignore t :which-key "Multiple cursors")
	"m l" #'mc/edit-lines
	"m n" #'mc/mark-next-like-this
	"m p" #'mc/mark-previous-like-this
	"m a" #'mc/mark-all-like-this))

(keymap-global-set "<escape>" #'keyboard-escape-quit)
(keymap-global-set "C-=" #'text-scale-increase)
(keymap-global-set "C--" #'text-scale-decrease)
(keymap-global-set "C-0" (lambda () (interactive) (text-scale-set 0)))

;;; Appearance

(use-package doom-themes
  :ensure t
  :demand t
  :config
  (add-to-list 'custom-theme-load-path (locate-user-emacs-file "themes"))
  (load-theme 'doom-tartarus t)
  (doom-themes-org-config))

(use-package spacious-padding
  :ensure t
  :hook (after-init . spacious-padding-mode)
  :custom
  (spacious-padding-widths
   '(:internal-border-width 8 :mode-line-width 1 :tab-width 4
     :fringe-width 6 :right-divider-width 10)))

(use-package which-key
  :hook (after-init . which-key-mode))

(use-package rainbow-delimiters
  :ensure t
  :hook (prog-mode . rainbow-delimiters-mode))

(use-package highlight-numbers
  :ensure t
  :hook (prog-mode . highlight-numbers-mode))

(use-package popper
  :ensure t
  :bind ("C-`" . popper-toggle)
  :hook (after-init . popper-mode)
  :custom (popper-reference-buffers '("\\*.*\\*")))

;;; Completion

(use-package vertico
  :ensure t
  :hook (after-init . vertico-mode))

(use-package marginalia
  :ensure t
  :hook (after-init . marginalia-mode))

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless substring))
  (completion-category-overrides '((file (styles partial-completion)))))

(use-package consult
  :ensure t
  :bind (([remap project-switch-to-buffer] . consult-project-buffer)
         ([remap isearch-forward] . consult-line))
  :custom
  (xref-show-xrefs-function #'consult-xref)
  (xref-show-definitions-function #'consult-xref))

(use-package helpful
  :ensure t
  :commands (helpful-callable helpful-key helpful-symbol))

(use-package cape
  :ensure t
  :commands (cape-dabbrev cape-file)
  :init
  (add-hook 'completion-at-point-functions #'cape-dabbrev 10)
  (add-hook 'completion-at-point-functions #'cape-file 20))

(use-package corfu
  :ensure t
  :hook ((after-init . global-corfu-mode)
         (after-init . corfu-history-mode)
         (after-init . corfu-popupinfo-mode))
  :custom
  (tab-always-indent 'complete)
  (corfu-auto t)
  (corfu-cycle t)
  (corfu-preview-current nil)
  (corfu-popupinfo-delay '(0.5 . 0.25)))

;;; Programming and version control

(use-package magit :ensure t :commands magit-status)

(use-package diff-hl
  :ensure t
  :hook ((after-init . global-diff-hl-mode)
         (magit-post-refresh . diff-hl-magit-post-refresh)))

(use-package nix-mode :ensure t :mode "\\.nix\\'")

(use-package zig-mode
  :ensure t
  :mode "\\.zig\\'"
  :custom (zig-format-on-save nil))

(use-package cider :ensure t :hook (clojure-mode . cider-mode))

(use-package paredit
  :ensure t
  :hook ((emacs-lisp-mode clojure-mode) . enable-paredit-mode))

(use-package eglot
  :hook (zig-mode . eglot-ensure)
  :custom (eglot-send-changes-idle-time 0.1))

(use-package eldoc-box
  :ensure t
  :commands eldoc-box-help-at-point)

(use-package multiple-cursors
  :ensure t
  :commands (mc/edit-lines
             mc/mark-next-like-this
             mc/mark-previous-like-this
             mc/mark-all-like-this))

(use-package yasnippet :ensure t :hook (prog-mode . yas-minor-mode))

(require 'warnings)
(add-to-list 'warning-suppress-types '(files missing-lexbind-cookie))
(add-to-list 'load-path (locate-user-emacs-file "modes"))
(autoload 'jai-mode "jai-mode" nil t)
(autoload 'odin-mode "odin-mode" nil t)
(add-to-list 'auto-mode-alist '("\\.jai\\'" . jai-mode))
(add-to-list 'auto-mode-alist '("\\.odin\\'" . odin-mode))

(defun swarn/programming-line-numbers ()
  "Show relative line numbers in ordinary programming buffers."
  (when (< (buffer-size) 100000)
    (setq-local display-line-numbers-type 'relative)
    (display-line-numbers-mode 1)))

(add-hook 'prog-mode-hook #'swarn/programming-line-numbers)

;;; Files and shell

(use-package dired
  :hook ((dired-mode . dired-hide-details-mode)
         (dired-mode . hl-line-mode))
  :custom
  (dired-recursive-copies 'always)
  (dired-recursive-deletes 'top)
  (dired-dwim-target t)
  :config
  (put 'dired-find-alternate-file 'disabled nil))

(use-package dired-subtree
  :ensure t
  :bind (:map dired-mode-map
              ("TAB" . dired-subtree-toggle)
              ("<tab>" . dired-subtree-toggle)
              ("<backtab>" . dired-subtree-remove))
  :custom (dired-subtree-use-backgrounds nil))

(use-package eat
  :ensure t
  :hook ((eshell-mode . eat-eshell-mode)
         (eshell-mode . eat-eshell-visual-command-mode)))

(use-package eshell-syntax-highlighting
  :ensure t
  :hook (eshell-mode . eshell-syntax-highlighting-mode))

(defun swarn/eshell-prompt ()
  "Show the current directory and a lambda prompt in Eshell."
  (concat (propertize (abbreviate-file-name (eshell/pwd))
                      'face 'font-lock-keyword-face)
          (propertize " λ " 'face 'font-lock-builtin-face)))

(use-package eshell
  :custom
  (eshell-banner-message "")
  (eshell-prompt-function #'swarn/eshell-prompt)
  (eshell-prompt-regexp "^[^\n]* λ "))

;;; Defaults

(setq user-full-name "Swarnaditya Singh"
      user-mail-address "swarnadityasingh@pm.me"
      use-short-answers t
      read-process-output-max (* 1024 1024)
      scroll-margin 3
      scroll-conservatively 101
      scroll-preserve-screen-position t
      auto-revert-verbose nil
      global-auto-revert-non-file-buffers t
      completion-ignore-case t)

(setq-default tab-width 4
              indent-tabs-mode t
              truncate-lines nil
              line-spacing 0.08
              cursor-type 'bar)

(dolist (mode '(global-visual-line-mode global-hl-line-mode global-auto-revert-mode global-so-long-mode
                global-prettify-symbols-mode electric-pair-mode recentf-mode
                size-indication-mode column-number-mode pixel-scroll-precision-mode
                savehist-mode save-place-mode delete-selection-mode))
  (funcall mode 1))

;;; init.el ends here
