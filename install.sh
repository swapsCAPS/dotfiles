read -p "Symlink using -f (y/n)?" CONT
git config core.hooksPath githooks
mkdir -p ~/.config ~/.config/rex ~/.claude ~/.codex ~/.config/opencode

git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting

if [ "$CONT" = "y" ]; then
  ln -sf "$(pwd)/.aliases" ~/.aliases
  ln -sf "$(pwd)/.zshrc" ~/.zshrc
  ln -sf "$(pwd)/.editorconfig" ~/.editorconfig
  ln -sf "$(pwd)/.eslintrc.js" ~/.eslintrc.js
  rm -rf ~/.config/mise
  ln -sf "$(pwd)/.config/mise" ~/.config/.
  ln -sf "$(pwd)/.config/starship.toml" ~/.config/.
  ln -sf "$(pwd)/.config/rex/init.lua" ~/.config/rex/init.lua
  ln -sf "$(pwd)/agents/AGENTS.md" ~/.claude/CLAUDE.md
  ln -sf "$(pwd)/agents/AGENTS.md" ~/.codex/AGENTS.md
  ln -sf "$(pwd)/agents/AGENTS.md" ~/.config/opencode/AGENTS.md
  ln -sf "$(pwd)/claude/settings.json" ~/.claude/settings.json
else
  ln -s "$(pwd)/.aliases" ~/.aliases
  ln -s "$(pwd)/.zshrc" ~/.zshrc
  ln -s "$(pwd)/.editorconfig" ~/.editorconfig
  ln -s "$(pwd)/.eslintrc.js" ~/.eslintrc.js
  rm -rf ~/.config/mise
  ln -s "$(pwd)/.config/mise" ~/.config/.
  ln -s "$(pwd)/.config/starship.toml" ~/.config/.
  ln -s "$(pwd)/.config/rex/init.lua" ~/.config/rex/init.lua
  ln -s "$(pwd)/agents/AGENTS.md" ~/.claude/CLAUDE.md
  ln -s "$(pwd)/agents/AGENTS.md" ~/.codex/AGENTS.md
  ln -s "$(pwd)/agents/AGENTS.md" ~/.config/opencode/AGENTS.md
  ln -s "$(pwd)/claude/settings.json" ~/.claude/settings.json
fi

# Agent skills: agents/skills is linked to ~/.config/agents/skills, then into each agent.
# -n replaces an existing link instead of creating one inside the linked dir.
for skill in "$(pwd)"/agents/skills/*/; do
  name="$(basename "$skill")"
  mkdir -p ~/.config/agents/skills
  ln -sfn "${skill%/}" ~/.config/agents/skills/"$name"
  for dir in ~/.claude/skills ~/.claude-personal/skills ~/.codex/skills ~/.config/opencode/skills; do
    mkdir -p "$dir"
    ln -sfn ~/.config/agents/skills/"$name" "$dir/$name"
  done
done
mkdir -p ~/.local/bin
ln -sfn ~/.config/agents/skills/apple-notes/scripts/apple-notes ~/.local/bin/apple-notes
