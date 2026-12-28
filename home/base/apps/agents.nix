{ inputs, ... }:
let
  plugins = inputs.claude-plugins + "/plugins";
  frontend = plugins + "/frontend-design";
in
{
  programs.mcp = {
    enable = true;
    servers.context7.url = "https://mcp.context7.com/mcp";
  };

  programs.codex = {
    enable = true;
    enableMcpIntegration = true;
    skills.frontend-design = frontend + "/skills/frontend-design";
    mutableSettings = true;
    plugins = [ inputs.superpowers ];
  };

  programs.claude-code = {
    enable = true;
    settings.attribution.commit = "";
    settings.attribution.pr = "";
    enableMcpIntegration = true;
    plugins = {
      superpowers = inputs.superpowers;
      frontend-design = frontend;
      code-review = plugins + "/code-review";
    };
  };
}
