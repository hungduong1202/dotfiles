{
  pkgs,
  lib,
  ...
}: {
  programs.mise = {
    enable = true;
    enableZshIntegration = true;

    globalConfig = {
      tools = {
        node = "lts";
        python = "3.12";
        uv = "0.11.28";
        rust = "stable";
        poetry = "latest";
        java = "corretto-17";
        julia = "latest";
        "npm:@nestjs/cli" = "latest";
      };

      settings = {
        experimental = true;
        verbose = false;
        auto_install = true;
        idiomatic_version_file_enable_tools = [];
      };

      env = {
        MISE_NODE_COREPACK = "true";
      };
    };
  };
}
