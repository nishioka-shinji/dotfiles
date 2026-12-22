# ============================================================
# PATH
# ============================================================
export PATH="$HOME/.local/bin:$PATH"   # claude など

# ============================================================
# 補完（git/kubectl/gcloud などのサブコマンド・オプション補完を有効化）
# ============================================================
autoload -Uz compinit && compinit

# ============================================================
# mise（helm, python, terraform などのバージョン管理）
# ============================================================
eval "$(mise activate zsh)"

# ============================================================
# Prompt (git ステータス表示)
# ============================================================
autoload -Uz vcs_info
setopt prompt_subst
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' stagedstr "%F{magenta}!"
zstyle ':vcs_info:git:*' unstagedstr "%F{yellow}+"
zstyle ':vcs_info:*' formats "%F{cyan}%c%u[%b]%f"
zstyle ':vcs_info:*' actionformats '[%b|%a]'
# 新規(untracked)ファイルがあれば赤い ? を付ける
zstyle ':vcs_info:git*+set-message:*' hooks git-untracked
+vi-git-untracked() {
  if [[ -n $(git ls-files --others --exclude-standard 2>/dev/null) ]]; then
    hook_com[unstaged]+='%F{red}?'
  fi
}
precmd () { vcs_info }

PROMPT='
[%B%F{red}%n@%m%f%b:%F{green}%~%f]%F{cyan}$vcs_info_msg_0_%f
%F{yellow}$%f '

# ============================================================
# Plugins
# ============================================================
# zsh-autosuggestions (brew)
if [ -f "$(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]; then
  source "$(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi

claude-box() {
  local ip ifc
  mkdir -p ~/claude-container/config || return 1
  container start egress-proxy >/dev/null 2>&1 || \
    container run -d --name egress-proxy --cap-drop ALL \
      --network default --network claude-internal egress-proxy >/dev/null || return 1
  ip=$(container exec egress-proxy hostname -I | tr ' ' '\n' | grep '^192\.168\.200\.')
  [ -n "$ip" ] || { echo "proxy IP not found" >&2; return 1; }
  ifc=$(route -n get "$ip" | awk '/interface:/{print $2}')
  [[ "$ifc" == bridge* ]] || { echo "unexpected interface: $ifc" >&2; return 1; }
  echo "block drop in quick on $ifc all" | sudo pfctl -q -a com.apple/claude -f - || return 1
  sudo pfctl -s info 2>/dev/null | grep -q 'Status: Enabled' || sudo pfctl -q -E || return 1
  container run --rm -it -c 4 -m 4g --cap-drop ALL \
    --network claude-internal --no-dns \
    -e HTTPS_PROXY=http://$ip:3128 -e HTTP_PROXY=http://$ip:3128 \
    -e CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1 \
    -v "$PWD":/work -v ~/claude-container/config:/claude-config \
    claude-code:slim claude "$@"
}

# ============================================================
# マシン固有設定（このPC専用・リポジトリ管理外）
# ============================================================
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
