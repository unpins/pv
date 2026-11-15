# pv for Windows-x86_64 via cosmocc (POSIX layer: termios, SIGWINCH, poll). ELF→pv.exe
# via the cosmo apelink hook.
{ lib }:
pkgs:
(lib.cosmoStaticCross pkgs).pv
