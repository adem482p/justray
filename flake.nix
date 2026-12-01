{
  description = "justray — StatusNotifierItem host for Linux";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; config.allowUnfree = true; };

      justray = pkgs.buildGoModule {
        pname = "justray";
        version = "r8.423d27c";

        src = ./.;

        vendorHash = "sha256-R9sElMtfmorrT0m0nirdM4oSC5xiddQdoOUN4DxOOYQ=";

        subPackages = [ "cmd/tray" ];

        nativeBuildInputs = [
          pkgs.pkg-config
          pkgs.qt6.wrapQtAppsHook
        ];

        buildInputs = [
          pkgs.dbus
          pkgs.qt6.qtbase
          pkgs.qt6.qtsvg
        ];

        env = {
          CGO_ENABLED = "1";
        };

        postInstall = ''
          install -Dm644 README.md $out/share/doc/justray/README.md
        '';

        meta = with pkgs.lib; {
          description = "A StatusNotifierItem host for Linux";
          homepage = "https://github.com/adem482p/tray";
          license = licenses.unfree;
          platforms = platforms.linux;
          mainProgram = "tray";
        };
      };
    in
    {
      packages.${system} = {
        default = justray;
        tray = justray;
        justray = justray;
      };

      apps.${system}.default = {
        type = "app";
        program = "${justray}/bin/tray";
      };
    };
}
