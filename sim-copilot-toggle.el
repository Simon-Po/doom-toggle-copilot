;;; sim-copilot-toggle.el --- Global Copilot toggle with Company interop -*- lexical-binding: t; -*-

;; Author: Simon Pohl
;; Version: 0.1.0
;; Package-Requires: ((emacs "27.1"))
;; Keywords: convenience, tools
;; URL: https://github.com/Simon-po/doom-toggle-copilot

;;; Commentary:
;; A small utility to toggle copilot.el globally in programming buffers.
;; When enabled, this package can temporarily disable `company-mode` to
;; reduce completion conflicts, and later restore each buffer's prior state.

;;; Code:

(defgroup sim-copilot-toggle nil
  "Global Copilot toggle helpers."
  :group 'tools
  :prefix "sim-copilot-toggle-")

;; External declarations for byte-compilers and linters.
(defvar copilot-idle-delay)
(defvar copilot-log-level)
(defvar copilot-max-char-warning-disable)
(declare-function copilot-mode "copilot" (&optional arg))
(declare-function company-mode "company" (&optional arg))

(defcustom sim-copilot-toggle-target-mode 'prog-mode
  "Major mode parent used to decide where Copilot is managed."
  :type 'symbol
  :group 'sim-copilot-toggle)

(defcustom sim-copilot-toggle-activation-hook 'prog-mode-hook
  "Hook where Copilot should auto-enable while global mode is active."
  :type 'symbol
  :group 'sim-copilot-toggle)

(defcustom sim-copilot-toggle-disable-company t
  "When non-nil, disable `company-mode` while Copilot is enabled."
  :type 'boolean
  :group 'sim-copilot-toggle)

(defcustom sim-copilot-toggle-idle-delay 0.35
  "Idle delay for Copilot suggestions."
  :type 'number
  :group 'sim-copilot-toggle)

(defcustom sim-copilot-toggle-log-level 'error
  "Log level forwarded to Copilot."
  :type 'symbol
  :group 'sim-copilot-toggle)

(defcustom sim-copilot-toggle-max-char-warning-disable t
  "When non-nil, suppress Copilot max character warnings."
  :type 'boolean
  :group 'sim-copilot-toggle)

(defvar sim-copilot-toggle-enabled nil
  "Whether Copilot is currently enabled by `sim-copilot-toggle-toggle`.")

(defvar-local sim-copilot-toggle--company-was-enabled nil
  "Buffer-local marker for restoring `company-mode` after Copilot is disabled.")

(defun sim-copilot-toggle--available-p ()
  "Return non-nil when copilot.el can be loaded."
  (or (featurep 'copilot)
      (require 'copilot nil t)))

(defun sim-copilot-toggle--target-buffer-p ()
  "Return non-nil when the current buffer should be managed."
  (derived-mode-p sim-copilot-toggle-target-mode))

(defun sim-copilot-toggle--apply-settings ()
  "Apply user settings to Copilot variables."
  (setq copilot-idle-delay sim-copilot-toggle-idle-delay
        copilot-log-level sim-copilot-toggle-log-level
        copilot-max-char-warning-disable sim-copilot-toggle-max-char-warning-disable))

(defun sim-copilot-toggle--disable-company-in-current-buffer ()
  "Disable `company-mode` in current buffer and remember prior state."
  (when (and sim-copilot-toggle-disable-company (fboundp 'company-mode))
    (setq-local sim-copilot-toggle--company-was-enabled (bound-and-true-p company-mode))
    (when sim-copilot-toggle--company-was-enabled
      (company-mode -1))))

(defun sim-copilot-toggle--restore-company-in-current-buffer ()
  "Restore `company-mode` in current buffer when it was previously enabled."
  (when (and sim-copilot-toggle-disable-company
             (fboundp 'company-mode)
             sim-copilot-toggle--company-was-enabled)
    (company-mode 1))
  (setq-local sim-copilot-toggle--company-was-enabled nil))

(defun sim-copilot-toggle--enable-in-current-buffer ()
  "Enable Copilot in current buffer when buffer is in scope."
  (when (and sim-copilot-toggle-enabled (sim-copilot-toggle--target-buffer-p))
    (copilot-mode 1)
    (sim-copilot-toggle--disable-company-in-current-buffer)))

(defun sim-copilot-toggle--disable-in-current-buffer ()
  "Disable Copilot in current buffer and restore companion modes."
  (when (sim-copilot-toggle--target-buffer-p)
    (copilot-mode -1)
    (sim-copilot-toggle--restore-company-in-current-buffer)))

(defun sim-copilot-toggle--for-each-target-buffer (fn)
  "Call FN in every live buffer managed by this package."
  (dolist (buf (buffer-list))
    (when (buffer-live-p buf)
      (with-current-buffer buf
        (when (sim-copilot-toggle--target-buffer-p)
          (funcall fn))))))

;;;###autoload
(defun sim-copilot-toggle-enable ()
  "Enable Copilot globally for target buffers."
  (interactive)
  (unless (sim-copilot-toggle--available-p)
    (user-error "Package copilot.el is not available"))

  (setq sim-copilot-toggle-enabled t)
  (sim-copilot-toggle--apply-settings)
  (add-hook sim-copilot-toggle-activation-hook #'sim-copilot-toggle--enable-in-current-buffer)
  (sim-copilot-toggle--for-each-target-buffer #'sim-copilot-toggle--enable-in-current-buffer)
  (message "Copilot enabled globally"))

;;;###autoload
(defun sim-copilot-toggle-disable ()
  "Disable Copilot globally for target buffers."
  (interactive)
  (setq sim-copilot-toggle-enabled nil)
  (remove-hook sim-copilot-toggle-activation-hook #'sim-copilot-toggle--enable-in-current-buffer)
  (when (sim-copilot-toggle--available-p)
    (sim-copilot-toggle--for-each-target-buffer #'sim-copilot-toggle--disable-in-current-buffer))
  (message "Copilot disabled globally"))

;;;###autoload
(defun sim-copilot-toggle-toggle ()
  "Toggle Copilot globally for target buffers."
  (interactive)
  (if sim-copilot-toggle-enabled
      (sim-copilot-toggle-disable)
    (sim-copilot-toggle-enable)))

;; Backward-compatible aliases for earlier local configs.
(defalias 'sim/toggle-copilot #'sim-copilot-toggle-toggle)
(defalias 'sim/copilot-enable #'sim-copilot-toggle-enable)
(defalias 'sim/copilot-disable #'sim-copilot-toggle-disable)
(defalias 'sim-toggle-copilot #'sim-copilot-toggle-toggle)

(provide 'sim-copilot-toggle)
;;; sim-copilot-toggle.el ends here
