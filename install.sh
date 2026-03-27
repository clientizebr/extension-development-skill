#!/bin/bash
#
# Instala a skill de desenvolvimento de extensões da Clientize no Claude Code.
#
# Uso:
#   curl -fsSL https://raw.githubusercontent.com/clientizebr/extension-development-skill/main/install.sh | bash
#

set -e

REPO="git@github.com:clientizebr/extension-development-skill.git"
REPO_HTTPS="https://github.com/clientizebr/extension-development-skill.git"
SKILL_DIR="$HOME/.claude/skills/clientize-extension-development"

echo ""
echo "  🔧 Clientize Extension Development Skill"
echo "  ─────────────────────────────────────────"
echo ""

if [ -d "$SKILL_DIR" ]; then
    echo "  ⟳  Atualizando skill existente..."
    cd "$SKILL_DIR" && git pull --quiet
    echo "  ✓  Skill atualizada com sucesso!"
else
    echo "  ↓  Instalando skill..."
    mkdir -p "$HOME/.claude/skills"
    git clone --quiet "$REPO_HTTPS" "$SKILL_DIR" 2>/dev/null || git clone --quiet "$REPO" "$SKILL_DIR"
    echo "  ✓  Skill instalada com sucesso!"
fi

echo ""
echo "  Localização: $SKILL_DIR"
echo ""
echo "  Abra o Claude Code e a skill estará disponível automaticamente."
echo "  Use /clientize-extension-development ou pergunte sobre extensões."
echo ""
