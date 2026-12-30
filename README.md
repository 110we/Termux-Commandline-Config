# Termux-Commandline-Config

**TCC 2.1.1** is a zero-external-dependency Bash environment detector and configuration adaptation engine for Termux and compatible Unix-like shells.

## What it does

1. Detects OS/kernel, architecture, Bash version, Termux/Android markers, writable HOME, package-manager presence, and optional command capabilities.
2. Selects a conservative platform profile for Termux, Android shells, Linux, macOS, BSD, or generic Unix.
3. Generates reviewable Bash code based on detected capabilities.
4. Validates generated code with `bash -n`, backs up an existing generated profile, and only applies it after an explicit command.
5. Supports restoring the latest profile backup.
6. Provides a Chinese command/code dictionary and an interactive command assembly studio with syntax pre-check and explicit execution confirmation.

## Zero-dependency policy

- No Python, Node.js, Ruby, third-party runtime, network fetch, or package installation.
- Bash is the runtime. Common base utilities such as `uname`, `command`, `cp`, `mv`, and `date` are used where available.
- Optional commands such as `getprop`, `pkg`, `git`, `curl`, `awk`, `sed`, `tar`, and `openssl` are detected, never installed.
- TCC never runs a package manager or requests root privileges.

## Install

Clone or download the repository, then run:

```bash
bash install.sh
```

The installer copies TCC into `~/.termux-commandline-config` and adds one marked loader block to `~/.bashrc`. Existing user configuration is retained.

## Commands

```bash
tcc help
tcc detect
tcc doctor
tcc adapt
tcc adapt --diff
tcc adapt --apply
tcc adapt --restore
tcc dict list
tcc dict search grep
tcc dict show chmod
tcc studio
```

- `tcc adapt` prints generated code; it does not write files.
- `tcc adapt --diff` compares generated code with the installed profile when `diff` is available.
- `tcc adapt --apply` syntax-checks generated code, backs up the previous generated profile, then atomically replaces only TCC's generated profile.
- `tcc adapt --restore` restores the latest backup and preserves the current profile as a pre-restore copy.

### Chinese dictionary and command studio

- `tcc dict list [category]` lists built-in command and Bash-code entries.
- `tcc dict search <keyword>` searches command names, categories, and Chinese explanations.
- `tcc dict show <id>` shows purpose, parameter notes, example, and risk label.
- `tcc studio` lets users assemble selected entries by typing their IDs, then runs `bash -n` against the assembled script and displays the result.
- Execution is never automatic: it requires two explicit confirmation phrases. The current pre-run stage checks shell syntax only; it does not sandbox commands or guarantee that runtime side effects are safe. Review the script before authorizing it.

The generated profile is loaded by the next new Bash session. It uses conservative interactive history defaults only when the user has not already set them. It does not change PATH, shell startup files, system files, permissions, or root state.

## Uninstall

```bash
bash install.sh --uninstall
```

Uninstall removes only the marked loader block and TCC's own directory.

## Runtime requirements

- Bash 4.0 or newer is recommended.
- Real Termux/Android device testing is still required for platform-specific behavior. CI tests use an isolated Linux environment and simulated Termux environment markers.

## Tests

```bash
bash tests/test_all.sh
```
