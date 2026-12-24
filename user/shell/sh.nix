{
  config,
  pkgs,
  lib,
  ...
}:
let
  # My shell aliases
  myAliases = {
    ag = "rg";
    c = "clear";
    cb = "cargo build";
    cc = "cargo clean";
    cr = "cargo run";
    f = "fd --hidden";
    ga = "git add";
    gam = "git am";
    gam3 = "git am --3way";
    gamc = "git am --continue";
    gau = "git add --update";
    gb = "git branch";
    gbl = "git blame -w";
    gc = "git commit --verbose";
    gca = "git commit --amend";
    gcl = "git clean";
    gco = "git checkout";
    gcp = "git cherry-pick";
    gd = "git diff";
    gf = "git fetch";
    gfa = "git fetch --all";
    gl = "git pull";
    glo = "git log";
    gloo = "git log --oneline --decorate";
    glop = "git log -p";
    glog = lib.strings.concatStrings [
      "git log --graph --abbrev-commit --decorate --format=format:"
      "'%C(bold blue)%h%C(reset) - %C(bold green)(%ar)%C(reset) "
      "%C(white)%s%C(reset) %C(dim white)- %an%C(reset)%C(auto)%d%C(reset)' --all"
    ];
    gm = "git merge";
    gp = "git push";
    gr = "git remote";
    grb = "git rebase";
    grbc = "git rebase --continue";
    grs = "git restore";
    grsh = "git restore --staged --worktree";
    grst = "git reset";
    grsth = "git reset --hard";
    gs = "git status";
    gsh = "git show";
    gst = "git status";
    gsta = "git stash";
    gstad = "git stash drop";
    gstal = "git stash list";
    gstap = "git stash pop";
    gsw = "git switch";
    gt = "git tag";
    gtl = "git tag --list";
    grep = "grep --color=auto --exclude-dir={.bzr,CVS,.git,.hg,.svn,.idea,.tox}";
    history = "history 0";
    h = "history";
    l = "ls -lah";
    la = "ls -Ah";
    less = "less -Ri"; # Show colors, smart case
    ll = "ls -lh";
    ls = "ls --color";
    nfu = "nix flake update --flake ~/.dotfiles";
    nrs = "sudo nixos-rebuild switch --flake ~/.dotfiles --print-build-logs --show-trace";
    nhs = "home-manager switch --flake ~/.dotfiles --show-trace --print-build-logs";
    o = "xdg-open";
    rg = "rg -S"; # Smart case
    v = "nvim";
    vi = "nvim";
    vim = "nvim";
    ze = "vi ~/.dotfiles/user/shell/sh.nix";
    zl = "_zsh_rebuild && source $ZDOTDIR/.zshrc";
  };
in
{
  imports = [
    ./tmux.nix
  ];

  home.packages = with pkgs; [
    fd
    fzf
    zsh-fzf-tab
  ];

  home.file.".p10k.zsh" = {
    source = ./p10k.zsh;
  };

  programs.zsh = {
    enable = true;
    dotDir = "${config.xdg.configHome}/zsh";
    # history = {
    #   ignoreAllDups = true;
    #   ignoreSpace = true;
    #   save = 10000;
    #   share = true;
    # };
    plugins = [
      {
        name = "powerlevel10k";
        src = pkgs.zsh-powerlevel10k;
        file = "share/zsh-powerlevel10k/powerlevel10k.zsh-theme";
      }
    ];
    syntaxHighlighting.enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    shellAliases = myAliases;

    initContent = ''
      # zsh-syntax-highlighting, zsh-completions, and zsh-autosuggestions
      # should already be setup by HM.
      source ${pkgs.fzf}/share/fzf/key-bindings.zsh
      source ${pkgs.fzf}/share/fzf/completion.zsh
      # source ${pkgs.zsh-fzf-tab}/share/fzf-tab/fzf-tab.plugin.zsh
      source ~/.p10k.zsh

      HISTSIZE=10000
      HISTFILE=~/.zsh_history
      SAVEHIST=$HISTSIZE
      HISTDUP=erase
      setopt appendhistory
      setopt sharehistory
      setopt hist_ignore_space
      setopt hist_ignore_all_dups
      setopt hist_ignore_dups
      setopt hist_save_no_dups
      setopt hist_find_no_dups

      zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}' # Case-insensitive tab-complete
      zstyle ':completion:*' list-colors "''${(s.:.)LS_COLORS}" # Colored tab-complete
      zstyle ':completion:*' menu select # Make tab-complete cycling highlight the item
      # REMOVE THESE 3 IF ZSH-FZF-TAB IS NOT INSTALLED
      # zstyle ':completion:*' menu no
      # zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'
      # zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls --color $realpath'

      # History search completion by pressing up/down
      autoload -U history-search-end
      zle -N history-beginning-search-backward-end history-search-end
      zle -N history-beginning-search-forward-end history-search-end
      bindkey '^[OA' history-beginning-search-backward-end   # Up
      bindkey '^[[A' history-beginning-search-backward-end   # Up
      bindkey '^[OB' history-beginning-search-forward-end # Down
      bindkey '^[[B' history-beginning-search-forward-end # Down

      bindkey '\e[1~' beginning-of-line            # Home
      bindkey '\e[7~' beginning-of-line            # Home
      bindkey '\e[H'  beginning-of-line            # Home
      bindkey '\eOH'  beginning-of-line            # Home

      bindkey '\e[4~' end-of-line                  # End
      bindkey '\e[8~' end-of-line                  # End
      bindkey '\e[F ' end-of-line                  # End
      bindkey '\eOF'  end-of-line                  # End

      bindkey '^?'    backward-delete-char         # Backspace
      bindkey '\e[3~' delete-char                  # Del
      # bindkey '\e[3;5~' delete-char                # sometimes Del, sometimes C-Del
      bindkey '\e[2~' overwrite-mode               # Ins

      bindkey '^H'      backward-kill-word         # C-Backspace

      bindkey '5~'      kill-word                  # C-Del
      bindkey '^[[3;5~' kill-word                  # C-Del
      bindkey '^[[3^'   kill-word                  # C-Del

      bindkey "^[[1;5H" backward-kill-line         # C-Home
      bindkey "^[[7^"   backward-kill-line         # C-Home

      bindkey "^[[1;5F" kill-line                  # C-End
      bindkey "^[[8^"   kill-line                  # C-End

      bindkey '^[[1;5C' forward-word               # C-Right
      bindkey '^[0c'    forward-word               # C-Right
      bindkey '^[[5C'   forward-word               # C-Right

      bindkey '^[[1;5D' backward-word              # C-Left
      bindkey '^[0d'    backward-word              # C-Left
      bindkey '^[[5D'   backward-word              # C-Left

      # Functions

      # (n)ix (s)hell
      function ns() {
        package=$1
        nix shell "nixpkgs#''${package}"
      }

      # (n)ix (s)hell (r)un - Shorthand for nix shell nixpkgs#<$1> -c <$1|[$2]>
      function nsr() {
        if [ $# -lt 1 -o $# -gt 2 ]; then
          echo "Syntax: nsr <package> [command]"
          return 1
        fi
        package=$1
        if [ $# -eq 1 ]; then
          command=$1
        else
          command=$2
        fi
        nix shell "nixpkgs#''${package}" -c "$command"
      }

      function vf() {
        nvim $(find -iname "$1")
      }

      function grbf() {
        local git_status=$(git status)
        if echo $git_status | grep 'Changes not staged' || echo $git_status | grep 'working tree clean'; then
          return 1
        fi
        local old_commit_message=$(git log -1 --pretty=format:%B)
        git reset --soft HEAD~
        git commit -m "$old_commit_message"
      }

      # (s)ymbolic link (t)o (f)ile - Convert a symbolic link to a real file
      function stf() {
        cp --remove-destination "$(readlink "$1")" "$1"
      }

      function _zsh_rebuild() {
        (
          cd ~/.dotfiles \
            && git add -u \
            && home-manager switch --flake . --show-trace --print-build-logs
        ) > /dev/null 2>&1
        if [ "$?" -ne 0 ]; then
          echo "Failed to rebuild .zsh"
          return 1
        fi
      }

      function y() {
        local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
        yazi "$@" --cwd-file="$tmp"
        IFS= read -r -d ''' cwd < "$tmp"
        [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
        rm -f -- "$tmp"
      }
    '';
    # bindkey -s ^f "tmux-sessionizer\n"

    # oh-my-zsh = {
    #   enable = true;
    #   theme = "refined";
    #   plugins = [
    #     "git"
    #   ];
    # };
  };

  # home.file.".local/bin/tmux-sessionizer" = {
  #   source = ./scripts/tmux-sessionizer;
  #   executable = true;
  # };

  programs.bash = {
    enable = true;
    enableCompletion = true;
    shellAliases = myAliases;
  };

  home.shell.enableShellIntegration = true;

  # home.packages = with pkgs; [
  #   disfetch lolcat cowsay onefetch
  #   gnugrep gnused
  #   bat eza bottom fd bc
  #   direnv nix-direnv
  # ];

  programs.direnv.enable = true;
  programs.direnv.enableZshIntegration = true;
  programs.direnv.nix-direnv.enable = true;
}
