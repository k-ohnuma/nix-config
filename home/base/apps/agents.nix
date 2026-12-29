{ inputs, libx, ... }:
let
  claudePlugins = inputs.claude-plugins + "/plugins";
  frontendDesign = claudePlugins + "/frontend-design";

  sharedSkills = {
    cross-review = libx.relativeToRoot "skills/cross-review";
    develop-feature = libx.relativeToRoot "skills/develop-feature";
    herdr = inputs.herdr-src + "/skills/herdr";
    implement-feature = libx.relativeToRoot "skills/implement-feature";
    plan-feature = libx.relativeToRoot "skills/plan-feature";
    review-pr = libx.relativeToRoot "skills/review-pr";
  };
in
{
  programs.mcp = {
    enable = true;
    servers.context7.url = "https://mcp.context7.com/mcp";
  };

  programs.codex = {
    enable = true;
    enableMcpIntegration = true;
    mutableSettings = true;

    skills = sharedSkills // {
      frontend-design = frontendDesign + "/skills/frontend-design";
    };
    plugins = [ inputs.superpowers ];
  };

  programs.claude-code = {
    enable = true;
    enableMcpIntegration = true;

    settings.attribution = {
      commit = "";
      pr = "";
    };

    skills = sharedSkills;
    plugins = {
      superpowers = inputs.superpowers;
      frontend-design = frontendDesign;
      code-review = claudePlugins + "/code-review";
    };
  };
}
