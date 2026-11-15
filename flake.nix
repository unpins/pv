{
  description = "pv (pipe viewer) as a single self-contained binary";

  nixConfig = {
    extra-substituters = [ "https://unpins.cachix.org" ];
    extra-trusted-public-keys = [ "unpins.cachix.org-1:DDaShjbZ8VvcqxeTcAU3kV9vxZQBlyb7V/uLBHfTynI=" ];
  };

  inputs.unpins-lib.url = "github:unpins/nix-lib";

  # pv (pipe viewer) — show progress of data through a pipe. Single binary,
  # no aliases. Native from pkgsStatic.pv; Windows through Cosmopolitan
  # (cosmo.nix), since pv needs termios, SIGWINCH and poll.
  outputs = { self, unpins-lib }:
    let lib = unpins-lib.lib;
    in
    lib.mkStandaloneFlake {
      inherit self;
      name = "pv";

      # Build via the unpin-llvm engine + emit a bitcode multicall module.
      engine = "unpin-llvm";
      multicall = {
        programs = [{ name = "pv"; }];
        # The Windows build still bakes its own $out/share/locale as the
        # gettext directory: dead in the .exe, but Nix counts it as a runtime
        # reference and drags the build closure behind it.
        removeReferences = [ "pv-x86_64-unknown-cosmo" ];
      };
      # `pv --version` → "pv 1.10.5\nCopyright … Andrew Wood\n…". Match the stable
      # author line rather than the version number (survives nixpkgs pv bumps).
      smoke = [ "--version" ];
      smokePattern = "Andrew Wood";
      # The --remote tests pass control files through /run/user/<uid> or
      # $HOME/.pv; the build sandbox has neither, so HOME points somewhere
      # writable.
      build = pkgs: pkgs.pkgsStatic.pv.overrideAttrs {
        # darwin stays off until checked on the Mac: on the macos-14 runner
        # two timing tests (--eta plausible values, --size) fail.
        doCheck = pkgs.stdenv.hostPlatform.isLinux
          && pkgs.stdenv.buildPlatform.canExecute pkgs.stdenv.hostPlatform;
        preCheck = ''export HOME="$TMPDIR"'';
        # LOCALEDIR is compiled from make's $(localedir), the build's own
        # prefix; look translations up where upstream's prefix=/usr puts them.
        buildFlags = [ "localedir=/usr/share/locale" ];
      };
      windowsBuild = import ./cosmo.nix { inherit lib; };
    };
}
