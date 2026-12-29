# Termux-Commandline-Config

**TCC** is a zero-external-dependency Bash environment detector and configuration adapter for Termux and compatible Unix-like shells.

## Principles

- No Python, Node.js, Ruby, package manager, network download, or third-party runtime is required.
- Runs with Bash; optional system commands are detected, never installed.
- Detects the current environment before generating a configuration fragment.
- Prints generated code by default. Writing it requires the explicit `tcc adapt --apply` command.
- Installation adds a clearly marked loader block to `~/.bashrc`; it does not replace the user's existing configuration.
- Uninstallation removes only the marked loader block and TCC's own directory.

## Install

Clone or download this repository, then run:

```bash
bash install.sh
```

Start a new Bash session and run:

```bash
tcc help
tcc detect
tcc doctor
```

## Environment adaptation

Preview the generated shell code:

```bash
tcc adapt
```

Save it to `~/.termux-commandline-config/environment.generated.sh`:

```bash
tcc adapt --apply
```

The generated file is loaded by the next new Bash session. TCC does not overwrite `.bashrc`, `.profile`, or other user files beyond adding/removing its own marked loader block.

## Uninstall

```bash
bash install.sh --uninstall
```

## Runtime requirements

- Bash 4.0 or newer is recommended.
- Core features use Bash builtins and standard utilities available in typical Termux/Linux environments.
- `getprop`, `pkg`, `git`, and `curl` are optional capabilities. Their absence does not block installation or basic operation.
- No package installation is attempted.

## Tests

Run:

```bash
bash tests/test_all.sh
```

Tests run in an isolated temporary HOME. A successful local test does not replace validation on a real Android/Termux device.
