# home.nix
{ pkgs, ... }:
{
  home.username = "henrik";
  home.homeDirectory = "/home/henrik";
  home.stateVersion = "24.05";

  programs.vscode = {
    enable = true;
    profiles.default.userSettings = {
      "editor.formatOnSave" = true;
      "python.languageServer" = "Pylance";
      "explorer.confirmDragAndDrop" = false;
    };
    profiles.default.extensions = with pkgs.vscode-extensions; [
		ms-python.python
		ms-python.vscode-pylance
		aaron-bond.better-comments
		dart-code.dart-code
		ms-azuretools.vscode-docker
		dart-code.flutter
		eamodio.gitlens
		jnoortheen.nix-ide
		vscodevim.vim
		continue.continue
    ];
  };

  home.file.".continue/config.yaml".text = ''
    name: Local config
    version: 1.0.0
    schema: v1

    models:
      - name: Qwen2.5-Coder 14B
        provider: ollama
        model: qwen2.5-coder:14b
        apiBase: http://localhost:11434
        roles:
          - chat
          - edit
          - apply

      - name: Qwen3 14b
        provider: ollama
	model: qwen3:14b
	apiBase: http://localhost:11434
	roles:
	  - chat
	  - edit
	  - apply

      - name: Qwen2.5-Coder 1.5B (Autocomplete)
        provider: ollama
        model: qwen2.5-coder:1.5b-base
        apiBase: http://localhost:11434
        roles:
          - autocomplete
  '';

  home.file.".config/opencode/opencode.json".text = ''
    {
  "$schema": "https://opencode.ai/config.json",
  "provider": {
    "ollama": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "Ollama (lokal)",
      "options": {
        "baseURL": "http://localhost:11434/v1"
      },
      "models": {
        "qwen2.5-coder:14b": {
          "name": "Qwen2.5 Coder 14B"
        },
	"qwen3:14b": {
	 "name": "Qwen3 14B"
	}
      }
    }
  }
}
  '';

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    
    stdlib = ''
      use_devenv() {
        watch_file devenv.nix
        watch_file devenv.yaml
        watch_file devenv.lock
        eval "$(devenv print-dev-env)"
      }
    '';
  };

  programs.zen-browser = {
	enable = true;
	setAsDefaultBrowser = true;

	profiles.default = {
		isDefault = true;
		extensions.packages = with pkgs.nur.repos.rycee.firefox-addons; [
			ublock-origin
			keepassxc-browser
		];
		settings = {
			"extensions.autoDisableScopes" = 0;
		};
	};
  };
}
