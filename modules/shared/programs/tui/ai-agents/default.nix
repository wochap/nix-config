{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

let
  cfg = config._custom.programs.ai-agents;
  inherit (config._custom.globals) userName configDirectory;
  hmConfig = config.home-manager.users.${userName};
  new-project = pkgs.writeScriptBin "new-project" (builtins.readFile ./scripts/new-project.sh);
  skills = {
    agenttap = ../../../../../packages/agenttap/skill;
    openspec-pipeline = ../../../../../packages/openspec-pipeline/skill;
  };
  # Skills shipped inside packages, linked from the Nix store
  aiCfg = config._custom.services.ai;
  packageSkills =
    lib.optionalAttrs (aiCfg.enable && aiCfg.webscoop.enable) {
      webscoop-use-recipe = "${inputs.webscoop}/skills/webscoop-use-recipe";
      webscoop-control-tab = "${inputs.webscoop}/skills/webscoop-control-tab";
      webscoop-author-recipe = "${inputs.webscoop}/skills/webscoop-author-recipe";
      wt = "${inputs.wt}/skill";
    }
    // lib.optionalAttrs (aiCfg.enable && aiCfg.wosarcher.enable) {
      wosarcher = "${inputs.wosarcher}/skill";
    };
  mkSkillLinks =
    dir:
    lib.mapAttrs' (
      name: path:
      lib.nameValuePair "${dir}/${name}" { source = lib._custom.relativeSymlink configDirectory path; }
    ) skills
    // lib.mapAttrs' (name: path: lib.nameValuePair "${dir}/${name}" { source = path; }) packageSkills;
  # Global instructions file each agent reads; all point to one source of truth
  instructionsTargets = [
    ".claude/CLAUDE.md"
    ".codex/AGENTS.md"
    ".pi/agent/AGENTS.md"
    ".qwen/QWEN.md"
    ".config/opencode/AGENTS.md"
    ".gemini/GEMINI.md"
  ];
  instructionsLinks = lib.genAttrs instructionsTargets (_: {
    source = lib._custom.relativeSymlink configDirectory ./dotfiles/AGENTS.md;
  });
in
{
  imports = [
    ./sessiontap
    ./cartridge
    ./test-prompts
  ];

  options._custom.programs.ai-agents = {
    enable = lib.mkEnableOption { };
    enableSkills = lib.mkEnableOption { };
    enableInstructions = lib.mkEnableOption { };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      _custom.rtk
      playwright-mcp
      playwright-driver
      inputs.antigravity-nix.packages.${pkgs.stdenv.hostPlatform.system}.google-antigravity-cli # CLI
      new-project
      _custom.openspec-pipeline
      _custom.agenttap
    ];

    _custom.hm = {
      home = {
        packages = with pkgs; [ bubblewrap ];

        shellAliases = {
          agenttap-sandbox = "agenttap-sandbox ";
          ai-sandbox = "agenttap-sandbox ";
        };

        sessionVariables = {
          OPENSPEC_TELEMETRY = "0";
          CAVEMAN_DEFAULT_MODE = "ultra";
        };

        file =
          lib.optionalAttrs cfg.enableSkills (
            mkSkillLinks ".claude/skills" // mkSkillLinks ".agents/skills"
          )
          // lib.optionalAttrs cfg.enableInstructions instructionsLinks
          // {
            ".claude/statusline.sh" = {
              source = ./scripts/claude-statusline.sh;
              executable = true;
            };
            ".gemini/antigravity-cli/statusline.sh" = {
              source = ./scripts/agy-statusline.sh;
              executable = true;
            };
            ".gemini/antigravity-cli/hooks.json".source =
              lib._custom.relativeSymlink configDirectory ./dotfiles/agy/hooks.json;
            ".gemini/config/hooks.json".source =
              lib._custom.relativeSymlink configDirectory ./dotfiles/agy/hooks.json;
            ".qwen/hooks/qwen-notify.sh" = {
              source = ./scripts/qwen-notify.sh;
              executable = true;
            };

            ".codex/model-catalog.local.json".source =
              lib._custom.relativeSymlink configDirectory ./dotfiles/codex/model-catalog.local.json;
          };

        symlinks = {
          "${hmConfig.home.homeDirectory}/.gemini/antigravity-cli/skills" =
            "${hmConfig.home.homeDirectory}/.agents/skills";
        };

        copyFiles = {
          ".claude/settings.json".source = ./dotfiles/claude-settings.json;
          ".qwen/settings.json".source = ./dotfiles/qwen-settings.json;
          ".pi/agent/settings.json".source = ./dotfiles/pi/settings.json;
          ".pi/agent/models.json".source = ./dotfiles/pi/models.json;
          ".codex/config.toml".source = ./dotfiles/codex/config.toml;
          ".codex/hooks.json".source = ./dotfiles/codex/hooks.json;
          ".config/opencode/opencode.jsonc".source = ./dotfiles/opencode-settings.jsonc;
          ".gemini/antigravity-cli/settings.json".source = ./dotfiles/agy/settings.json;
        };
      };

      xdg.configFile."opencode/plugins/opencode-notify.ts".source = ./scripts/opencode-notify.ts;
    };
  };
}
