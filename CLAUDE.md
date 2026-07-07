# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is a tmux configuration directory containing:
- Main tmux configuration file (`tmux.conf`)
- Collection of tmux plugins managed by TPM (Tmux Plugin Manager)
- Custom key bindings and settings for enhanced tmux workflow

## Key Configuration Files

- `tmux.conf`: Main tmux configuration file with custom key bindings, plugin declarations, and settings
- `plugins/`: Directory containing all tmux plugins managed by TPM

## Plugin Management

The configuration uses TPM (Tmux Plugin Manager) for plugin management:

- Plugins are declared in `tmux.conf` with `set -g @plugin 'plugin-name'`
- Install plugins: `prefix + I` (Ctrl-Space + I)
- Update plugins: `prefix + U` (Ctrl-Space + U)
- Remove plugins: `prefix + alt + u` (Ctrl-Space + alt + u)

## Key Bindings

- **Prefix key**: `C-Space` (Ctrl+Space) instead of default `C-b`
- **Window navigation**: 
  - `M-H` (Alt+H) / `C-p` (prefix + Ctrl+p): previous window
  - `M-L` (Alt+L) / `C-n` (prefix + Ctrl+n): next window
- **Session navigation**:
  - `prefix + o`: toggle between last/previous session
- **Clear history**: `C-k` (Ctrl+k) clears tmux buffer history
- **Vi mode**: Enabled with custom copy-mode bindings
  - `prefix + v`: enter copy mode
  - `v`: begin selection in copy mode
  - `C-v`: rectangle toggle in copy mode
  - `y`: copy selection and cancel
- **Pane splitting**: `"` for horizontal split, `%` for vertical split (both maintain current path)
- **Pane management**: `prefix + x` kill pane (skips confirmation prompt)
- **Session switching**: `prefix + s` opens sesh session manager with fzf
- **Open pane in editor**: `prefix + e` captures pane content and opens in nvim

## Active Plugins

Core plugins in use:
- **tpm**: Tmux Plugin Manager
- **tmux-yank**: Enhanced copy functionality
- **tmux-fzf-url**: Open URLs from tmux with fzf
- **tmux-nerd-font-window-name**: Nerd font icons in window names
- **vim-tmux-navigator**: Seamless navigation between tmux and vim
- **tmux-notify**: Desktop notifications from tmux
- **tmux-sessionx**: Enhanced session management with fzf
- **tmux-floax**: Floating window functionality

## Configuration Customization

When modifying the configuration:
1. Edit `tmux.conf` for main settings
2. Reload configuration: `prefix + r` or restart tmux
3. Plugin-specific settings are prefixed with `@plugin-name`
4. Custom status bar with directory display and gitmux integration

## Common Tasks

- **Reload config**: Restart tmux or source the config file
- **Install new plugin**: Add to `tmux.conf` and run `prefix + I`
- **Remove plugin**: Remove from `tmux.conf` and run `prefix + alt + u`
- **Session management**: Use tmux-fzf-session-switch with configured `s` key
- **Copy mode**: `prefix + [` to enter, vi-style bindings active