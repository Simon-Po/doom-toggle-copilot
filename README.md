# sim-copilot-toggle

A small Emacs utility to toggle `copilot.el` globally in programming buffers.

## Why

- Clean way of emulating the vs-code toggle for copilot optionally disabling `company-mode` to keep the UI clean

## Features

- Global toggle command: `sim-copilot-toggle-toggle`
- Explicit commands: `sim-copilot-toggle-enable`, `sim-copilot-toggle-disable`
- Buffer-safe `company-mode` restoration per buffer.

## Install Doom Emacs only

1. Install with Doom's `package!` when using straight.
2. Require the package and configure keybindings.

`packages.el`:

```elisp
;; If copilot is not installed
(package! copilot :recipe (:host github :repo "copilot-emacs/copilot.el"))
(package! sim-copilot-toggle
  :recipe (:host github :repo "Simon-po/doom-toggle-copilot"))
```

`config.el`:

```elisp
(require 'sim-copilot-toggle)

(setq sim-copilot-toggle-idle-delay 0.35
      sim-copilot-toggle-log-level 'error
      sim-copilot-toggle-max-char-warning-disable t
      sim-copilot-toggle-disable-company t)

(map! :leader
      :desc "Toggle Copilot globally"
      "t C" #'sim-copilot-toggle-toggle)

(add-to-list 'warning-suppress-types '(copilot))
```

Run `doom sync` after updating `packages.el`.

## Customization

- `sim-copilot-toggle-target-mode` (default: `prog-mode`)
- `sim-copilot-toggle-activation-hook` (default: `prog-mode-hook`)
- `sim-copilot-toggle-disable-company` (default: `t`)
- `sim-copilot-toggle-idle-delay` (default: `0.35`)
- `sim-copilot-toggle-log-level` (default: `'error`)
- `sim-copilot-toggle-max-char-warning-disable` (default: `t`)

## Notes

- If `copilot.el` is not available, `sim-copilot-toggle-enable` raises a clear error.
- This package does not install `copilot.el`, it only orchestrates it.

## License

This project is released under the [MIT License](./LICENSE).
