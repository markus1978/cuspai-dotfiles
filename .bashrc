export BASH_SILENCE_DEPRECATION_WARNING=1
export OBJC_DISABLE_INITIALIZE_FORK_SAFETY=YES
export EDITOR=vim
export XDG_CONFIG_HOME="$HOME/.config"
export LANG=en_US.UTF-8

# bash vim mode
set -o vi

# prompt and colors
alias ls='ls --color=auto'
export STARSHIP_CONFIG="$HOME/.config/coderv2/dotfiles/.starship.toml"
eval "$(starship init bash)"

# bash completion
source /usr/share/bash-completion/completions/git
source /etc/bash_completion.d/gcloud
source /usr/share/bash-completion/completions/docker
eval "$(gh completion -s bash)"
eval "$(kubectl completion bash)"
gh-branch-delete-merged-closed() {
  gh pr list --author "@me" --state merged --state closed --json headRefName --template '{{range .}}{{.headRefName}}{{"\n"}}{{end}}' | xargs git branch -Dq -- 2>/dev/null
}
gh-main() {
  git checkout main && git pull && git submodule update --init --recursive
}
source "$HOME/.config/coderv2/dotfiles/gt-complete.sh"
source "$HOME/.config/coderv2/dotfiles/just-complete.sh"

# fzf
eval "$(fzf --bash)"
export FZF_DEFAULT_OPTS=" \
--color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8 \
--color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc \
--color=marker:#f5e0dc,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8"
if [ -f "$HOME/.config/coderv2/dotfiles/fzf-git.sh" ]; then
  source "$HOME/.config/coderv2/dotfiles/fzf-git.sh"
fi

# pyenv
# export PYENV_ROOT="$HOME/.pyenv"
# [[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
# eval "$(pyenv init - bash)"
alias python-default="pixi shell --manifest-path third-party/resolves/python-default/pyproject.toml"

unset GITHUB_TOKEN

# gcloud/keyring
export GOOGLE_APPLICATION_CREDENTIALS=$HOME/.config/gcloud/application_default_credentials.json
export UV_KEYRING_PROVIDER=subprocess
export UV_INDEX_CUSPY_USERNAME=oauth2accesstoken
export PATH="/home/coder/.local/bin:$PATH"

# datahold
alias dh="python -m cuspy_datahold.cli"
alias dh-clean-pods="kubectl get pods | grep -v STATUS | grep -v Running | awk '{print $1}' | xargs kubectl delete pods --"

# secrets
if [ -f ~/.secrets.sh ]; then
 source ~/.secrets.sh
fi

# Source Coder startup environment
if [ -f "$HOME/.bashrc.startup" ]; then
   source "$HOME/.bashrc.startup"
fi

# CuspAI Platform Configuration (added by helpers/scripts)
if [[ -f "/home/coder/env.cusp" ]]; then
 source "/home/coder/env.cusp"
fi

# CuspAI Platform Configuration (added by helpers/scripts)
if [[ -f "/home/coder/cusp_profile.sh" ]]; then
 source "/home/coder/cusp_profile.sh"
fi


# CuspAI Platform Configuration (added by helpers/scripts)
if [[ -f "/etc/profile.d/cusp_profile.sh" ]]; then
  source "/etc/profile.d/cusp_profile.sh"
fi

. "$HOME/.cargo/env"

[[ -d "/run/user/$(id -u)" ]] && export XDG_RUNTIME_DIR="/run/user/$(id -u)"

# wt: list hc (herdr-core) terminals with the worktree their Claude session last touched
# wt <terminal>: cd into that worktree
wt() {
  if [ -z "$1" ]; then
    local t
    for t in $(herdr-core ls --json | jq -r '.terminals[].address'); do
      herdr-core get "$t" --json | jq -r '[.address, (.title // "" | .[0:30]), (.labels.worktree // "-")] | @tsv'
    done | column -t -s $'\t'
    return
  fi
  local path
  path="$(herdr-core get "$1" --json | jq -r '.labels.worktree_path // empty')"
  [ -n "$path" ] || { echo "wt: $1 has no worktree label yet" >&2; return 1; }
  cd "$path"
}
