# Phase 3b — Débats virtuels et synthèse

> Trois débats clés que l'équipe a (virtuellement) tenus pour figer le design. Format : positions, contre-arguments, décision.

---

## Débat 1 — "L'app doit-elle affirmer que l'intention modifie la réalité physique ?"

### Position A — Affirmation forte (McTaggart, Sheldrake, Lipton)
> "Les utilisateurs viennent pour ça. Si on relativise, on perd l'effet placebo et la motivation."

### Position B — Posture agnostique (Radin, Nelson, LeCun)
> "Les effets sont petits, controversés. Affirmer = pseudo-science. On peut dire 'la pratique a un effet sur toi, et statistiquement sur des aggrégats on observe X', sans extrapoler."

### Position C — Métaphore poétique (Bohm, Wheeler, Jung)
> "On ne décide pas de la métaphysique pour l'utilisateur. On donne le langage et les outils, l'utilisateur trouve son sens."

### Décision
**Position C avec souplesse.** Le copy de l'app est **poétique, jamais prescriptif**. On ne dit jamais "ceci va changer la réalité". On dit "explore", "ressens", "observe". Les statistiques de l'Oracle sont affichées sans interprétation forcée. Les fréquences Solfeggio sont présentées comme "tradition" et "expérience", pas comme "réparation ADN".

---

## Débat 2 — "Quelle est la fonction principale autour de laquelle tout s'organise ?"

### Position A — Cohérence cardiaque (McCraty, Porges, Kabat-Zinn)
> "C'est la seule fonction avec un effet physiologique robuste, immédiat, mesurable, et déjà commercialement validée (HeartMath, Calm)."

### Position B — Oracle d'intention (Radin, Nelson)
> "C'est l'expérience la plus unique et différenciante. C'est ce qui n'existe pas ailleurs."

### Position C — Rituel multimodal (Tesla, Ive, Rams)
> "L'utilisateur veut un **rituel complet**, pas un outil isolé. Toutes les modalités servent un même geste : émettre une intention."

### Décision
**Position C — orchestration**. L'écran d'accueil propose un **flux rituel guidé** (5 étapes : ancrage → respiration → fréquence → intention → relâche), où chaque étape utilise un capteur/émetteur différent. Les autres modules (Oracle, journal, magnétomètre) sont accessibles séparément.

Architecture résultante : **un flux principal + 4 outils autonomes**.

---

## Débat 3 — "L'IA doit-elle être centrale ou périphérique ?"

### Position A — Centrale (LeCun, Mistral team)
> "Avec 1B tokens gratuits et des modèles à 256k de contexte, on peut faire de l'IA un compagnon constant : interprète des signaux, formuleur d'intentions, journal automatique, conversation."

### Position B — Périphérique (Rams, Ive)
> "L'IA risque de devenir une couche qui dilue la pratique. Le silence est un outil. Trop d'IA = trop de bruit."

### Position C — Outil-à-la-demande (Jung, McTaggart)
> "L'IA est un confident accessible au choix de l'utilisateur, pas imposé. Comme un thérapeute qu'on consulte, pas un écouteur permanent."

### Décision
**Position C**. L'IA est accessible via :
- Un bouton **"Demander à la Sphère"** (l'avatar de l'IA dans l'app)
- Auto-suggestions ponctuelles **après** une session, jamais pendant
- Interprétation des patterns à long terme (journal mensuel)

**Pas** d'IA en temps réel pendant les sessions de méditation.

---

## Architecture finale validée

### Flux Rituel (écran principal)
1. **Ancrage** (30s) — accéléro/gyro stable, message "trouve une position"
2. **Cohérence** (3-5 min) — doigt sur la caméra, métronome respiratoire 0.1 Hz, HRV en temps réel, score affiché à la fin
3. **Fréquence** (1-2 min) — choix Solfeggio/binaural/Schumann + visualisation cymatique sur l'écran
4. **Intention** (libre) — formulation à voix haute (transcrite par Voxtral) ou texte, ancrage NFC optionnel
5. **Relâche** (60s) — Taptic Engine pattern de "lâcher prise", écran qui fade en noir

### Outils autonomes (onglets)
- **Oracle** — RNG quantique-style, formuler vœu binaire, voir biais cumulé
- **Champ** — visualisation temps réel magnétomètre + baromètre + accéléro
- **Journal** — entrées d'intention + synchronicités, vue chronologique, interprétation IA mensuelle
- **Sphère** (IA) — chat avec l'agent Mistral (système multi-modèles)

---

## ÉTAT REPRISE

Phase 3b complète. Prochaine étape : Phase 4a (Mistral integration design).
