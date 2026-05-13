# MISSION — Reality Resonance iOS

> **À toute IA / session future qui lit ce fichier** : ce document est la source de vérité. Lis-le en entier avant d'agir, puis consulte `LOG.md` pour le dernier état, et le fichier de la phase en cours.

---

## Contexte utilisateur

- **Utilisateur** : derteree (derteree@proton.me, GitHub: googlservice0ak-prog)
- **Matériel** : iPhone (modèle non précisé — supposer iPhone 12+ par défaut)
- **Workflow de déploiement** :
  1. Code poussé sur GitHub
  2. Compilation iOS via **GitHub Actions** (runner macOS gratuit)
  3. Artefact `.ipa` non-signé téléchargé
  4. Signature locale **7 jours** + sideload via **Sideloadly** sur l'iPhone
- **Conséquence technique majeure** : pas d'entitlements Apple privés, pas de capabilities qui nécessitent provisioning profile signé par Apple Developer Program payant. On reste sur des APIs publiques iOS + entitlements gratuits.

## Vision du projet

Construire une application iOS qui exploite **au maximum les émetteurs et récepteurs physiques de l'iPhone** (RF, optique, acoustique, magnétique, inertiel, biométrique) pour permettre à l'utilisateur de :

1. **Émettre des intentions / vœux** vers la réalité (sons, lumières, fréquences, champs)
2. **Recevoir / décoder** des signaux subtils de l'environnement (champ magnétique, ondes ambiantes, bruit de fond traduit)
3. **Reprogrammer / synchroniser son cerveau** via biofeedback (HRV par caméra), stimulation audio (entrainment, binauraux, solfeggio), stimulation visuelle (flicker)
4. **Comprendre / traduire l'incompréhensible** — pipeline IA (Mistral) qui interprète les signaux captés comme des "messages" symboliques

Cadre de l'utilisateur : *manifestation*, *tout est onde*, *effet observateur quantique*, *contrôle de la réalité par l'intention*. On ne juge pas le cadre, mais on distingue toujours dans la doc :
- **[ÉTABLI]** science consensus (ondes EM, biofeedback HRV, neuroplasticité, entrainment cérébral à fréquences basses, etc.)
- **[FRONTIÈRE]** recherche minoritaire mais publiée (IONS, PEAR, Radin, Sheldrake, Global Consciousness Project)
- **[SPÉCULATIF]** théorique, philosophique, ou métaphysique (Bohm, Penrose-Hameroff, manifestation, cymatique appliquée à l'intention)

L'app n'affirme rien de pseudo-scientifique à l'utilisateur final dans son interface — elle propose une **pratique** (rituel, méditation guidée, journal d'intention) augmentée par les capteurs.

## Phases

| # | Phase | Fichier | État |
|---|---|---|---|
| 1 | Recherche émetteurs/récepteurs iPhone | `01-hardware-iphone.md` | À FAIRE |
| 2 | Recherche scientifique ondes/conscience | `02-science-ondes.md` | À FAIRE |
| 3 | Équipe virtuelle (panel d'experts) | `03-equipe-virtuelle.md` | À FAIRE |
| 3b | Débats + synthèse | `04-debats-synthese.md` | À FAIRE |
| 4a | Mistral API research + agentique | `06-mistral-integration.md` | À FAIRE |
| 4b | Architecture app iOS | `05-architecture-app.md` | À FAIRE |
| 4c | Implémentation + CI GitHub Actions | dans le repo iOS | À FAIRE |

## Contraintes techniques fermes

- **iOS 17+** (Liquid Glass / Material 26 dispo à partir d'iOS 18-26)
- **Swift 5.9+ / SwiftUI** principal, UIKit ponctuel si nécessaire
- **Pas de compte Apple Developer payant** → IPA non-signé en sortie de CI
- **GitHub Actions** : runner `macos-latest`, build avec `xcodebuild` + `xcrun`, archive sans signature
- **APIs publiques uniquement** (CoreMotion, AVFoundation, CoreLocation, CoreBluetooth, NetworkExtension limité, CoreNFC pour lecture, CoreHaptics, etc.)
- **Pas d'accès matériel restreint** : pas d'UWB raw, pas de magnetometer raw au-delà de ce que CMMotionManager expose, pas de cellular baseband, pas de modulation RF custom (interdit par iOS sandbox)

## Sources de vérité pour la continuité

- `LOG.md` — journal horodaté de chaque étape (ajouter au-dessus, plus récent en haut)
- `MISSION.md` (ce fichier) — vision et plan global
- `01..06-*.md` — résultats de chaque phase
- `repo/` (à créer) — code source iOS

## Décisions utilisateur enregistrées

- ✓ Clé Mistral API : sauvegarde permanente (scope: user) — demandée
- ✓ Repo : créer un nouveau repo dédié — nom par défaut proposé `reality-resonance-ios` sur `googlservice0ak-prog`
- ⏳ Modèle iPhone précis : non précisé (cibler iPhone 12+ par sécurité)

## Si tu reprends cette mission

1. Lis ce fichier
2. Ouvre `LOG.md` pour voir la dernière étape complétée
3. Trouve la première phase non-cochée et reprends-la
4. Si une phase est partielle, son fichier `0X-*.md` contiendra un section `## ÉTAT REPRISE` à la fin
5. Mets à jour `LOG.md` à chaque action significative
