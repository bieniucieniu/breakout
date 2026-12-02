{ pkgs, config, ... }:
let
  root = config.devenv.root;
in
{
  # Pure JS project: no C toolchain needed.
  stdenv = pkgs.stdenvNoCC;

  packages = [
    pkgs.git
    pkgs.jq
  ];

  # Node matches the Dockerfile's node:26-alpine. pnpm switches itself to the
  # version pinned in package.json#packageManager.
  languages.javascript = {
    enable = true;
    package = pkgs.nodejs_26;
    pnpm = {
      enable = true;
      package = pkgs.pnpm;
      install.enable = true;
    };
  };

  # `vp` (Vite+) and other project CLIs come from node_modules/.bin.
  enterShell = /* bash */ ''
    export PATH="${root}/node_modules/.bin:$PATH"
    echo "node $(node --version)"
    echo "pnpm $(pnpm --version)"
    vp --version 2>/dev/null | head -n 1
  '';

  enterTest = /* bash */ ''
    node --version | grep -q '^v26\.'
    pnpm --version | grep -q '^12\.'
    vp --version
    vp check
    pnpm run build
  '';

  # `devenv up` runs the Vite dev server.
  processes.dev.exec = /* bash */ ''
    set -eu
    cd "${root}"
    exec vp dev
  '';
}
