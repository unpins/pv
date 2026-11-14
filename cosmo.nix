# pv for Windows-x86_64 via cosmocc (POSIX layer: termios, SIGWINCH, poll). ELF→pv.exe
# via the cosmo apelink hook. doCheck=false: the cosmo cross keeps tests on
# (APEs run on the build host) but we don't run them here.
{ lib }:
pkgs:
(lib.cosmoStaticCross pkgs).pv.overrideAttrs (_: { doCheck = false; })
