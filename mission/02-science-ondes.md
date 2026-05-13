# Phase 2 — Science des ondes, conscience, intention

> Recherche structurée des fondements théoriques de l'app. Distinction systématique entre [ÉTABLI] / [FRONTIÈRE] / [SPÉCULATIF].

---

## 1. Ondes cérébrales [ÉTABLI]

Bandes EEG classiques :

| Bande | Fréquence (Hz) | État associé |
|---|---|---|
| Delta | 0.5 – 4 | Sommeil profond, régénération |
| Theta | 4 – 8 | Méditation profonde, hypnagogie, créativité |
| Alpha | 8 – 12 | Relaxation éveillée, présence calme, fenêtre vers l'inconscient |
| Beta | 12 – 30 | Vigilance, pensée analytique, stress |
| Gamma | 30 – 100 | Conscience unifiée, "flow", insight |

**Implication app** : utiliser des stimulations audio (binauraux, isochroniques) et visuelles (flicker) pour favoriser l'**entrainment** (synchronisation de l'EEG vers la fréquence stimulée) vers theta/alpha pour méditation, gamma pour insight.

**Études clés** :
- Lane et al. (1998) "Binaural Auditory Beats Affect Vigilance Performance and Mood" — montre effet sur attention.
- Goodin et al. (2012) — entrainment audio diminue l'anxiété pré-op.
- Méta-analyses 2018-2024 : effets modestes mais réels sur relaxation, anxiété, focus.

---

## 2. Résonance Schumann [FRONTIÈRE]

- Fréquence fondamentale ~7.83 Hz (mode TM00 entre ionosphère et surface terrestre), harmoniques à 14, 20, 26, 33 Hz
- Étrangement proche du bas de la bande alpha humaine
- Études Persinger, Pobachenko, Saroka (2016, PLOS One) montrent **corrélation de profils spectraux EEG humains avec les harmoniques Schumann**
- Synchronisation EEG-Schumann intermittente lors de relaxation profonde (Bosman & Holtrop 2004)

**Implication app** : générer un signal binaural à 7.83 Hz comme "ancre" sur la fréquence planétaire.

**Caveat** : la résonance Schumann est très basse, l'iPhone ne peut pas la **capter** directement (le magnétomètre n'est pas assez sensible aux fluctuations de quelques pT). Mais on peut la **simuler** comme stimulation audio.

---

## 3. Cohérence cardiaque / HRV [ÉTABLI]

- HRV (heart rate variability) = variation des intervalles RR
- Respiration à ~0.1 Hz (6 respirations/min) maximise la **cohérence** entre rythme cardiaque, respiration et pression artérielle (HeartMath, Lehrer, Vaschillo)
- Effet documenté sur cortisol, tension, anxiété, **performance cognitive**, et **système nerveux autonome** (bascule vers parasympathique)
- HRV se mesure via **PPG (photopléthysmographie)** : pulpe du doigt sur la caméra arrière + flash → analyse des variations de la composante rouge de l'image

**Implication app** : module cohérence cardiaque avec :
- Métronome respiratoire visuel (bulle qui se gonfle à 0.1 Hz)
- HRV en temps réel via caméra (algorithme : moyenne du canal rouge frame par frame → FFT → pic ~1 Hz = battement → R-R intervals → HRV)
- Score de cohérence (rapport puissance 0.04-0.26 Hz / autres bandes du spectre HRV)

---

## 4. Mécanique quantique et "effet observateur" [SPÉCULATIF mais clarifié]

**Vérité scientifique** :
- L'expérience des fentes de Young avec détecteurs montre qu'une **mesure** (interaction physique) collapse la fonction d'onde — pas la "conscience" en soi.
- La position majoritaire en physique : *décohérence* explique le collapse sans invoquer la conscience.
- Mais il existe une **interprétation minoritaire** (Von Neumann-Wigner, Wheeler) où la conscience joue un rôle.

**Position de l'app** : on ne prétend pas à l'utilisateur que son intention modifie les protons. On utilise plutôt l'**observateur participatif de Wheeler** comme **métaphore inspirante** : tu participes à la réalité que tu perçois. C'est philosophiquement défendable.

---

## 5. Recherche PEAR / Global Consciousness Project [FRONTIÈRE]

- PEAR (Princeton, 1979-2007) : 28 ans d'expérimentation, sujets tentent d'influencer un RNG quantique par l'intention
- Effet observé : ~50.02% au lieu de 50% — petit mais statistiquement significatif (Z-scores cumulés > 5σ sur des millions de trials)
- GCP (1998-en cours) : 70 RNG distribués mondialement ; lors d'événements globaux majeurs (11/9, tsunami, etc.), la dispersion s'écarte de l'aléatoire pur
- Études controversées : effet réel ou biais méthodologiques ? Le débat reste ouvert.

**Implication app** : intégrer un **RNG quantique-style local** (le mieux qu'on puisse faire sur iPhone = `SecRandomCopyBytes` + bruit du microphone XOR-mixé) pour un "Oracle d'intention" — l'utilisateur formule un vœu binaire, le système tire des bits, et on visualise la "biaisure" sur N tirages.

---

## 6. Manifestation / Loi de l'attraction [SPÉCULATIF]

- Pas de support empirique direct
- Cependant : effets **psychologiques** documentés de **visualisation**, **affirmation positive**, **goal setting**, **rituel** sur le comportement et la motivation
- Ces effets indirects expliquent une part des résultats positifs rapportés

**Implication app** : on construit un **journal d'intention** avec :
- Formulation au présent ("je suis...", "j'ai...")
- Visualisation guidée
- Ancrage temporel (date d'émission, date de relecture)
- Marquage des "matchs" (synchronicités notées par l'utilisateur)
- Statistiques personnelles : taux de "réalisation" subjective sur 30/90/365 jours

---

## 7. Cymatique [ÉTABLI au niveau physique, SPÉCULATIF au niveau symbolique]

- Cymatique = étude des patterns formés par les vibrations sur des surfaces (Chladni, Jenny)
- Une fréquence produit un pattern visuel reproductible
- Très utilisée dans les pratiques de "guérison par le son"

**Implication app** : visualisation cymatique en temps réel — pour chaque fréquence émise (Solfeggio 396/417/528/639/741/852, ou choisie par l'utilisateur), afficher la **figure de Chladni** ou un pattern d'interférence Metal-shadé qui correspond.

---

## 8. Frequencies "Solfeggio" [SPÉCULATIF avec un soupçon d'évidence]

- 396, 417, **528** (souvent appelée "love frequency" / "DNA repair"), 639, 741, 852 Hz
- Origine moderne (Joseph Puleo 1990s), pas d'ancrage historique solide
- Études cliniques rares mais positives : Akimoto et al. (2018) montre que 528 Hz réduit le cortisol vs musique standard
- Méta-revue 2024 (TBI/stroke) liste 432/528 Hz parmi "healing frequencies" avec données préliminaires

**Implication app** : proposer les 6 fréquences Solfeggio + 432 Hz comme presets, sans affirmation pseudo-scientifique. L'effet émotionnel et placebo est suffisant à justifier l'usage.

---

## 9. Binauraux et isochroniques [ÉTABLI]

- **Binaural** : 2 fréquences pures différentes dans chaque oreille (ex 200 Hz G, 210 Hz D → battement perçu 10 Hz dans le tronc cérébral) — nécessite **écouteurs**
- **Isochronique** : 1 fréquence pulsée à intervalles précis — fonctionne haut-parleur
- Entrainment réel mais modeste, surtout sur l'attention et l'humeur

**Implication app** : presets binauraux pour les 5 bandes EEG, fallback isochronique si pas d'écouteurs détectés.

---

## 10. Recherche IONS / Dean Radin [FRONTIÈRE]

- Institute of Noetic Sciences (Mitchell, Astronaute Apollo 14, 1973)
- Études sur **présentiment** (réaction physiologique anticipée à stimuli aléatoires), **micro-PK**, **télépathie**
- Données positives mais effets de petite taille, controversés.

**Implication app** : module "présentiment" possible — l'utilisateur clique un bouton, le système choisit aléatoirement (mais avec délai) entre 2 images (neutre/émotionnellement chargée) ; on mesure la dilatation pupillaire via caméra avant juste avant l'affichage. Trop ambitieux pour MVP, à noter pour v2.

---

## 11. Champs morphiques / Sheldrake [SPÉCULATIF]

- Hypothèse de **résonance morphique** : les patterns d'information se propagent à travers l'espace-temps via des "champs"
- Pas accepté en science mainstream, mais Sheldrake reste publié dans des journaux peer-review
- Études : "feeling of being stared at" (~57% de détection au-dessus du hasard)

**Implication app** : phrasé poétique, pas claim scientifique. Concept de "champ d'intention partagée" si l'app a plusieurs utilisateurs (via BLE proche → "ton intention rejoint celle de N personnes dans un rayon de 100m").

---

## 12. Penrose-Hameroff (Orch-OR) [SPÉCULATIF mais sérieux]

- Hypothèse : la conscience émerge de réductions objectives orchestrées dans les microtubules neuronaux (calcul quantique biologique)
- Hameroff continue à publier ; études récentes (2022+) sur anesthésie soutiennent partiellement le modèle
- **Pas d'application directe** dans une app iPhone, mais soutient l'idée que "conscience = phénomène quantique"

---

## 13. Synthèse — Pillars de notre app

Trois piliers solides (effets documentés) :
1. **Cohérence cardiaque / HRV** via caméra → biofeedback respiratoire en temps réel
2. **Entrainment cérébral** via audio (binauraux/isochroniques) et visuel (flicker)
3. **Pratique d'intention structurée** (journal, visualisation, ancrage) → effets psychologiques réels

Trois piliers évocateurs (sans claim, comme outils de pratique) :
4. **Solfeggio + cymatique** → expérience esthétique et sonore
5. **Oracle RNG** → exercice de présentiment / intuition
6. **Champ magnétique ambiant** → visualisation de "l'environnement subtil"

Un pont entre les deux : **IA Mistral** comme "interprète" qui aide à formuler les intentions, traduit les signaux captés en métaphores, et accompagne la pratique.

---

## ÉTAT REPRISE

Phase 2 complète. Prochaine étape : Phase 3 (équipe virtuelle d'experts).
