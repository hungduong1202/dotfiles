_: {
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
        dotnet = "10.0.403"; # .NET 10 LTS SDK (pinned); add older SDKs per project via mise.toml / global.json
        julia = "latest";
        "npm:@nestjs/cli" = "latest";
        "dotnet:csharpier" = "latest"; # C# formatter (conform.nvim)
      };

      settings = {
        experimental = true;
        verbose = false;
        auto_install = true;
        idiomatic_version_file_enable_tools = [];
      };

      env = {
        MISE_NODE_COREPACK = "true";
        DOTNET_CLI_TELEMETRY_OPTOUT = "1";
        DOTNET_NOLOGO = "1";
      };
    };
  };
}
