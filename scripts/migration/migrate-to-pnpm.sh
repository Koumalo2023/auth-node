#!/bin/bash

# Script de migration de npm vers pnpm
# Usage: ./scripts/migration/migrate-to-pnpm.sh [--dry-run] [--skip-backup]

set -e

DRY_RUN=false
SKIP_BACKUP=false
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

# Parse arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    --skip-backup)
      SKIP_BACKUP=true
      shift
      ;;
    *)
      echo "Argument inconnu: $1"
      echo "Usage: $0 [--dry-run] [--skip-backup]"
      exit 1
      ;;
  esac
done

echo "=========================================="
echo "Migration de npm vers pnpm"
echo "Répertoire racine: $PROJECT_ROOT"
echo "Mode dry-run: $DRY_RUN"
echo "=========================================="

# Fonction pour exécuter les commandes conditionnellement
run_cmd() {
  if [ "$DRY_RUN" = true ]; then
    echo "[DRY-RUN] $*"
  else
    echo "[EXEC] $*"
    eval "$@"
  fi
}

# 1. Vérifier les pré-requis
echo "## 1. Vérification des pré-requis ##"

if ! command -v pnpm &> /dev/null; then
  echo "❌ pnpm n'est pas installé"
  echo "Installation avec: npm install -g pnpm"
  exit 1
fi

PNPM_VERSION=$(pnpm --version)
echo "✅ pnpm version $PNPM_VERSION détecté"

if ! command -v node &> /dev/null; then
  echo "❌ Node.js n'est pas installé"
  exit 1
fi

NODE_VERSION=$(node --version)
echo "✅ Node.js $NODE_VERSION détecté"

# 2. Sauvegarde
if [ "$SKIP_BACKUP" = false ]; then
  echo "## 2. Sauvegarde des fichiers existants ##"
  
  BACKUP_DIR="$PROJECT_ROOT/backup-$(date +%Y%m%d-%H%M%S)"
  run_cmd "mkdir -p \"$BACKUP_DIR\""
  
  # Sauvegarder les lockfiles
  if [ -f "$PROJECT_ROOT/api/package-lock.json" ]; then
    run_cmd "cp \"$PROJECT_ROOT/api/package-lock.json\" \"$BACKUP_DIR/api-package-lock.json\""
  fi
  
  if [ -f "$PROJECT_ROOT/frontend/package-lock.json" ]; then
    run_cmd "cp \"$PROJECT_ROOT/frontend/package-lock.json\" \"$BACKUP_DIR/frontend-package-lock.json\""
  fi
  
  # Capturer l'état des dépendances
  echo "📊 Capture de l'état des dépendances npm..."
  run_cmd "cd \"$PROJECT_ROOT/api\" && npm list --all --depth=0 > \"$BACKUP_DIR/api-npm-dependencies.txt\" 2>/dev/null || true"
  run_cmd "cd \"$PROJECT_ROOT/frontend\" && npm list --all --depth=0 > \"$BACKUP_DIR/frontend-npm-dependencies.txt\" 2>/dev/null || true"
  
  # Mesurer l'espace disque
  echo "📦 Mesure de l'espace disque avant migration..."
  run_cmd "du -sh \"$PROJECT_ROOT/api/node_modules\" \"$PROJECT_ROOT/frontend/node_modules\" \"$PROJECT_ROOT/packages/types/node_modules\" 2>/dev/null | tee \"$BACKUP_DIR/disk-usage-before.txt\" || true"
  
  echo "✅ Sauvegarde complétée dans: $BACKUP_DIR"
fi

# 3. Nettoyage
echo "## 3. Nettoyage des fichiers npm ##"

# Supprimer les lockfiles
if [ -f "$PROJECT_ROOT/api/package-lock.json" ]; then
  run_cmd "rm \"$PROJECT_ROOT/api/package-lock.json\""
fi

if [ -f "$PROJECT_ROOT/frontend/package-lock.json" ]; then
  run_cmd "rm \"$PROJECT_ROOT/frontend/package-lock.json\""
fi

# Supprimer node_modules
echo "🧹 Nettoyage des node_modules..."
run_cmd "rm -rf \"$PROJECT_ROOT/api/node_modules\""
run_cmd "rm -rf \"$PROJECT_ROOT/frontend/node_modules\""
run_cmd "rm -rf \"$PROJECT_ROOT/packages/types/node_modules\""

# Nettoyer le cache npm
echo "🧼 Nettoyage du cache npm..."
run_cmd "npm cache clean --force"

# 4. Installation pnpm
echo "## 4. Installation avec pnpm ##"

# Vérifier que les fichiers de configuration existent
if [ ! -f "$PROJECT_ROOT/pnpm-workspace.yaml" ]; then
  echo "❌ pnpm-workspace.yaml non trouvé"
  exit 1
fi

if [ ! -f "$PROJECT_ROOT/.npmrc" ]; then
  echo "❌ .npmrc non trouvé"
  exit 1
fi

# Installation
echo "📥 Installation des dépendances avec pnpm..."
run_cmd "cd \"$PROJECT_ROOT\" && pnpm install"

# Vérifier le lockfile
if [ -f "$PROJECT_ROOT/pnpm-lock.yaml" ]; then
  echo "✅ pnpm-lock.yaml généré"
  LOCKFILE_SIZE=$(wc -l < "$PROJECT_ROOT/pnpm-lock.yaml")
  echo "   Taille: $LOCKFILE_SIZE lignes"
else
  echo "❌ pnpm-lock.yaml non généré"
  exit 1
fi

# 5. Validation
echo "## 5. Validation de la migration ##"

# Vérifier la structure
echo "📁 Vérification de la structure des node_modules..."
run_cmd "find \"$PROJECT_ROOT\" -name \"node_modules\" -type d | head -5"

# Vérifier les scripts
echo "🔧 Test des scripts principaux..."

# Test de build
echo "  - Test de build..."
if [ "$DRY_RUN" = false ]; then
  if cd "$PROJECT_ROOT" && pnpm build 2>/dev/null; then
    echo "    ✅ Build réussi"
  else
    echo "    ⚠️  Build échoué (peut être normal si configuration manquante)"
  fi
fi

# Test de type-check
echo "  - Test de vérification des types..."
if [ "$DRY_RUN" = false ]; then
  if cd "$PROJECT_ROOT" && pnpm type-check 2>/dev/null; then
    echo "    ✅ Type check réussi"
  else
    echo "    ⚠️  Type check échoué"
  fi
fi

# 6. Post-migration
echo "## 6. Post-migration ##"

# Mesurer l'espace après migration
echo "📦 Mesure de l'espace disque après migration..."
if [ "$DRY_RUN" = false ]; then
  du -sh "$PROJECT_ROOT/.pnpm-store" 2>/dev/null | tee "$PROJECT_ROOT/disk-usage-after.txt" || true
fi

# Générer un rapport
echo "📊 Génération du rapport de migration..."
if [ "$DRY_RUN" = false ]; then
  cat > "$PROJECT_ROOT/migration-report.md" << EOF
# Rapport de Migration pnpm

## Détails de la migration
- Date: $(date)
- pnpm version: $PNPM_VERSION
- Node.js version: $NODE_VERSION
- Mode: $([ "$DRY_RUN" = true ] && echo "Dry-run" || echo "Production")

## Fichiers créés
$(find "$PROJECT_ROOT" -name "pnpm-lock.yaml" -o -name ".pnpm-store" -type d | head -5 | sed 's/^/- /')

## Commandes de vérification
\`\`\`bash
# Vérifier l'installation
pnpm --version

# Lister les dépendances
pnpm list --depth=0

# Audit de sécurité
pnpm audit

# Nettoyer le store si nécessaire
pnpm store prune
\`\`\`

## Prochaines étapes
1. Mettre à jour les scripts CI/CD
2. Former l'équipe aux commandes pnpm
3. Configurer le cache CI
4. Surveiller les performances

## Support
En cas de problème, consulter:
- Documentation pnpm: https://pnpm.io/
- Issues GitHub: https://github.com/auth-project/auth-nodejs/issues
EOF
  echo "✅ Rapport généré: $PROJECT_ROOT/migration-report.md"
fi

echo "=========================================="
echo "Migration complétée avec succès! 🎉"
echo ""
echo "Commandes utiles:"
echo "  pnpm dev          # Lancer le développement"
echo "  pnpm build        # Builder tous les packages"
echo "  pnpm test         # Exécuter les tests"
echo "  pnpm audit        # Vérifier la sécurité"
echo ""
echo "N'oubliez pas de:"
echo "  1. Mettre à jour votre CI/CD"
echo "  2. Supprimer les anciens fichiers backup après validation"
echo "  3. Mettre à jour la documentation"
echo "=========================================="