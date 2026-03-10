# Plan de Migration de npm vers pnpm

## 1. Vue d'Ensemble

**Objectif** : Migrer le projet auth-nodejs de npm vers pnpm avec une structure monorepo optimisée.

**Durée estimée** : 3-5 jours (selon la complexité des tests)

**Équipe nécessaire** : 1-2 développeurs

## 2. Pré-requis

### 2.1 Vérifications Initiales
- [ ] Node.js >= 20.0.0 installé
- [ ] Git disponible et dépôt à jour
- [ ] Backups des lockfiles existants
- [ ] Tests existants fonctionnels (baseline)

### 2.2 Installation de pnpm
```bash
# Installation globale
npm install -g pnpm

# Vérification de la version
pnpm --version  # Doit être >= 9.0.0
```

## 3. Phase 1 : Préparation (Jour 1)

### 3.1 Documentation de l'État Actuel
```bash
# 1. Capturer l'état des dépendances
npm list --all --depth=0 > npm-dependencies-before.txt

# 2. Mesurer l'espace disque
du -sh api/node_modules frontend/node_modules packages/types/node_modules

# 3. Exécuter les tests de référence
cd api && npm test
cd ../frontend && npm test
```

### 3.2 Nettoyage des Fichiers Existants
```bash
# Supprimer les lockfiles npm (après backup)
cp api/package-lock.json api/package-lock.json.backup
cp frontend/package-lock.json frontend/package-lock.json.backup

# Supprimer les node_modules
rm -rf api/node_modules frontend/node_modules packages/types/node_modules

# Nettoyer le cache npm
npm cache clean --force
```

### 3.3 Mise à Jour des Vulnérabilités Critiques
```bash
# Corriger les vulnérabilités connues avant migration
cd api && npm audit fix --force
cd ../frontend && npm audit fix
```

## 4. Phase 2 : Configuration (Jour 1-2)

### 4.1 Création des Fichiers de Configuration Racine

**Fichier : `pnpm-workspace.yaml`**
```yaml
packages:
  - 'api'
  - 'frontend'
  - 'packages/*'
```

**Fichier : `.npmrc` (configuration pnpm)**
```ini
# Utiliser le store global pour économiser l'espace
store-dir=.pnpm-store

# Toujours utiliser le lockfile
lockfile=true

# Éviter les installations automatiques
auto-install-peers=false

# Résolution stricte des dépendances
strict-peer-dependencies=true

# Préférer les versions exactes pour les dépendances de production
save-exact=true

# Exclure les dépendances optionnelles non nécessaires
optional=false
```

**Fichier : `package.json` racine**
```json
{
  "name": "auth-nodejs-monorepo",
  "version": "1.0.0",
  "private": true,
  "packageManager": "pnpm@9.0.0",
  "engines": {
    "node": ">=20.0.0",
    "pnpm": ">=9.0.0"
  },
  "scripts": {
    "dev": "pnpm --parallel dev",
    "build": "pnpm --recursive build",
    "test": "pnpm --recursive test",
    "lint": "pnpm --recursive lint",
    "format": "pnpm --recursive format",
    "type-check": "pnpm --recursive type-check",
    "audit": "pnpm --recursive audit",
    "clean": "pnpm --recursive clean",
    "install:all": "pnpm install",
    "docker:dev": "cd api && pnpm docker:dev",
    "docker:down": "cd api && pnpm docker:down"
  },
  "devDependencies": {
    "@types/node": "^20.0.0"
  }
}
```

### 4.2 Mise à Jour des `.gitignore`
Ajouter à `.gitignore` :
```
# pnpm
.pnpm-store/
node_modules/
pnpm-lock.yaml

# Backup files
*.backup
npm-dependencies-*.txt
```

### 4.3 Configuration des Packages Individuels

**Pour chaque package (api, frontend, packages/types)** :

1. **Vérifier les scripts** : S'assurer qu'ils sont compatibles pnpm
2. **Mettre à jour `engines`** :
```json
{
  "engines": {
    "node": ">=20.0.0",
    "pnpm": ">=9.0.0"
  }
}
```

3. **Ajouter `packageManager`** (optionnel) :
```json
{
  "packageManager": "pnpm@9.0.0"
}
```

## 5. Phase 3 : Migration (Jour 2-3)

### 5.1 Installation Initiale
```bash
# À la racine du projet
pnpm install

# Vérifier la création du lockfile
ls -la pnpm-lock.yaml

# Vérifier la structure des node_modules
find . -name "node_modules" -type d | head -5
```

### 5.2 Résolution des Problèmes Courants

**Problème 1 : Peer dependencies manquantes**
```bash
# Installer les peer dependencies manuellement si nécessaire
pnpm add -D @types/react @types/react-dom --filter frontend
```

**Problème 2 : Scripts incompatibles**
- Vérifier que les scripts `preinstall`/`postinstall` ne dépendent pas de npm
- Remplacer `npm run` par `pnpm run` dans les scripts

**Problème 3 : Résolutions de dépendances**
Si des conflits persistent, ajouter dans `package.json` racine :
```json
{
  "pnpm": {
    "overrides": {
      "esbuild": "^0.24.0",
      "tar": "^7.0.0"
    }
  }
}
```

### 5.3 Test de la Migration
```bash
# 1. Test des installations
pnpm --filter api install
pnpm --filter frontend install

# 2. Test des builds
pnpm build

# 3. Test des développements
pnpm dev  # Doit lancer api et frontend en parallèle

# 4. Test des tests
pnpm test
```

## 6. Phase 4 : Validation (Jour 3)

### 6.1 Tests Fonctionnels
```bash
# 1. Tests unitaires
pnpm --filter api test
pnpm --filter frontend test

# 2. Tests d'intégration
cd api && pnpm test:coverage
cd ../frontend && pnpm test --coverage

# 3. Vérification des types
pnpm type-check
```

### 6.2 Vérifications de Performance
```bash
# 1. Mesure de l'espace disque
du -sh .pnpm-store
du -sh api/node_modules frontend/node_modules

# 2. Temps d'installation
time pnpm install --frozen-lockfile

# 3. Comparaison avec l'état précédent
cat npm-dependencies-before.txt | wc -l
pnpm list --depth=0 | wc -l
```

### 6.3 Audit de Sécurité
```bash
# Audit complet
pnpm audit

# Audit par package
pnpm --filter api audit
pnpm --filter frontend audit
```

## 7. Phase 5 : Intégration CI/CD (Jour 4)

### 7.1 Mise à Jour des Workflows GitHub
**Fichier : `.github/workflows/ci.yml`**
```yaml
name: CI
on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      
      - name: Setup pnpm
        uses: pnpm/action-setup@v4
        with:
          version: 9.0.0
          
      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'
          cache: 'pnpm'
          
      - name: Install dependencies
        run: pnpm install --frozen-lockfile
        
      - name: Type check
        run: pnpm type-check
        
      - name: Lint
        run: pnpm lint
        
      - name: Test
        run: pnpm test
        
      - name: Security audit
        run: pnpm audit --audit-level=moderate
```

### 7.2 Configuration du Cache
```yaml
# Dans le workflow CI
- name: Cache pnpm store
  uses: actions/cache@v3
  with:
    path: ~/.pnpm-store
    key: ${{ runner.os }}-pnpm-${{ hashFiles('**/pnpm-lock.yaml') }}
    restore-keys: |
      ${{ runner.os }}-pnpm-
```

### 7.3 Mise à Jour des Scripts de Déploiement
Mettre à jour les scripts dans `scripts/cd/` :
- Remplacer `npm install` par `pnpm install --frozen-lockfile`
- Remplacer `npm run build` par `pnpm build`

## 8. Phase 6 : Documentation et Formation (Jour 5)

### 8.1 Mise à Jour de la Documentation
**Fichier : `README-pnpm.md`**
```markdown
# Migration vers pnpm - Guide de Développement

## Commandes Essentielles

### Installation
```bash
# Première installation
pnpm install

# Installation avec lockfile figé (CI)
pnpm install --frozen-lockfile
```

### Développement
```bash
# Lancer tous les services
pnpm dev

# Lancer un package spécifique
pnpm --filter api dev
pnpm --filter frontend dev
```

### Gestion des Dépendances
```bash
# Ajouter une dépendance
pnpm add <package> --filter <package-name>

# Ajouter une dev dependency
pnpm add -D <package> --filter <package-name>

# Mettre à jour les dépendances
pnpm update
pnpm outdated
```

### Maintenance
```bash
# Audit de sécurité
pnpm audit

# Nettoyage du store
pnpm store prune

# Liste des dépendances
pnpm list --depth=0
```
```

### 8.2 Formation de l'Équipe
- Session de 1 heure sur les différences npm/pnpm
- Guide des commandes équivalentes
- Bonnes pratiques pour le monorepo

### 8.3 Checklist de Validation Finale
- [ ] Tous les tests passent
- [ ] Builds réussis en production
- [ ] Audit de sécurité clean
- [ ] Documentation à jour
- [ ] CI/CD configuré
- [ ] Équipe formée

## 9. Rollback Plan

### 9.1 Conditions de Rollback
- Échec de plus de 20% des tests
- Problèmes de performance en production
- Incompatibilités critiques avec des outils existants

### 9.2 Procédure de Rollback
```bash
# 1. Restaurer les lockfiles backup
cp api/package-lock.json.backup api/package-lock.json
cp frontend/package-lock.json.backup frontend/package-lock.json

# 2. Supprimer les fichiers pnpm
rm -rf pnpm-lock.yaml .pnpm-store
rm -rf api/node_modules frontend/node_modules

# 3. Réinstaller avec npm
npm install

# 4. Vérifier le fonctionnement
npm test
```

## 10. Métriques de Suivi

### 10.1 Métriques à Capturer
| Métrique | Avant | Après | Cible |
|----------|-------|-------|-------|
| Taille node_modules | 800 MB | < 300 MB | -60% |
| Temps d'installation | 90s | < 40s | -55% |
| Nombre de vulnérabilités | 5+ | 0 | 0 |
| Temps de build | 120s | < 80s | -33% |

### 10.2 Surveillance Post-Migration
- Surveiller les erreurs d'installation pendant 2 semaines
- Collecter les feedbacks des développeurs
- Ajuster la configuration si nécessaire

## 11. Ressources Utiles

### Documentation
- [Documentation officielle pnpm](https://pnpm.io/)
- [Guide de migration npm → pnpm](https://pnpm.io/migration)
- [Configuration des workspaces](https://pnpm.io/workspaces)

### Outils de Dépannage
```bash
# Debug des dépendances
pnpm why <package>

# Visualisation de l'arbre des dépendances
pnpm list --depth=10

# Vérification des permissions
pnpm doctor
```

## 12. Conclusion

Ce plan de migration structuré en 6 phases permet une transition contrôlée et minimisant les risques. La clé du succès réside dans :

1. **Préparation minutieuse** : Backup et tests de référence
2. **Validation progressive** : Tests à chaque étape
3. **Documentation complète** : Guide pour l'équipe
4. **Plan de rollback** : Sécurité en cas de problème

La migration vers pnpm apportera des bénéfices significatifs en termes de performance, sécurité et maintenabilité, tout en établissant une base solide pour l'évolution future du monorepo.