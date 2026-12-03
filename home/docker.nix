{
  pkgs,
  pkgs-unstable,
  config,
  ...
}: let
  # nixpkgs 25.11's colima pulls lima 1.2.2, which is flagged insecure — use unstable.
  inherit (pkgs-unstable) colima;

  # Colima VM settings (Apple Silicon: vz + Rosetta for amd64 images, virtiofs mounts).
  # Changing these requires `colima delete` once for cpu/disk/vm-type to take effect.
  colimaArgs = [
    "--vm-type=vz"
    "--vz-rosetta"
    "--mount-type=virtiofs"
    "--cpu=4"
    "--memory=6"
    "--disk=60"
  ];
in {
  # Docker Desktop replacement: Colima (Lima VM) + plain docker CLI.
  home.packages =
    [colima]
    ++ (with pkgs; [
      docker-client
      docker-compose
      docker-buildx
      docker-credential-helpers # docker-credential-osxkeychain
      lazydocker
    ]);

  # `docker compose` / `docker buildx` subcommands. Linked file-by-file so
  # ~/.docker/config.json stays writable (docker login, colima context switching).
  home.file = {
    ".docker/cli-plugins/docker-compose".source = "${pkgs.docker-compose}/bin/docker-compose";
    ".docker/cli-plugins/docker-buildx".source = "${pkgs.docker-buildx}/bin/docker-buildx";
  };

  # Tools that ignore docker contexts (testcontainers, some IDEs) need the socket explicitly.
  home.sessionVariables = {
    DOCKER_HOST = "unix://${config.home.homeDirectory}/.colima/default/docker.sock";
    TESTCONTAINERS_DOCKER_SOCKET_OVERRIDE = "/var/run/docker.sock";
    TESTCONTAINERS_HOST_OVERRIDE = "127.0.0.1";
  };

  home.shellAliases = {
    d = "docker";
    dc = "docker compose";
    ld = "lazydocker";
  };

  # Start Colima at login and keep it running (replaces Docker Desktop's login item).
  launchd.agents.colima = {
    enable = true;
    config = {
      ProgramArguments = ["${colima}/bin/colima" "start" "--foreground"] ++ colimaArgs;
      EnvironmentVariables.PATH = "${colima}/bin:${pkgs.docker-client}/bin:/usr/bin:/bin:/usr/sbin:/sbin";
      RunAtLoad = true;
      KeepAlive.SuccessfulExit = false;
      ProcessType = "Interactive";
      StandardOutPath = "${config.home.homeDirectory}/.colima/launchd.log";
      StandardErrorPath = "${config.home.homeDirectory}/.colima/launchd.log";
    };
  };
}
