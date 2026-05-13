# Phase 4a — Intégration Mistral API & système agentique

> Recherche directe via l'API Mistral le 2026-05-13. Inventaire des modèles disponibles aujourd'hui, capacités, et design du système multi-agents.

---

## Endpoints

- Base URL : `https://api.mistral.ai`
- Auth : `Authorization: Bearer ${MISTRAL_API_KEY}`
- Endpoints principaux :
  - `GET /v1/models` — liste des modèles
  - `POST /v1/chat/completions` — completion conversationnelle (compatible OpenAI format)
  - `POST /v1/embeddings` — embeddings
  - `POST /v1/audio/transcriptions` — Voxtral (audio → texte)
  - `POST /v1/audio/speech` — Voxtral TTS
  - `POST /v1/ocr` — Mistral OCR
  - `POST /v1/moderations` — modération de contenu

## Modèles disponibles (interrogés en direct, mai 2026)

### Frontier (texte + vision)

| Alias | ID stable | Context | Capabilities |
|---|---|---|---|
| `mistral-large-latest` | `mistral-large-2512` | 262 144 | chat, vision, function calling, fine-tuning |
| `mistral-medium-latest` | `mistral-medium-2508` | 131 072 | chat, vision, function calling, fine-tuning |
| `mistral-medium-3-5` | `mistral-medium-2604` | 262 144 | chat, vision, **reasoning**, function calling |
| `mistral-small-latest` | `mistral-small-2603` | 262 144 | chat, vision, **reasoning**, function calling |

### Reasoning (Magistral)

| Alias | ID | Context | Cas d'usage |
|---|---|---|---|
| `magistral-medium-latest` | `magistral-medium-2509` | 131 072 | Réflexion structurée, méta-analyse, planification |
| `magistral-small-latest` | (alias de `mistral-small-2603`) | 262 144 | Reasoning rapide |

### Ministral (petits, edge-friendly)

| Alias | Context | Cas |
|---|---|---|
| `ministral-3b-latest` (3B) | 131k | Tâches simples, économique |
| `ministral-8b-latest` (8B) | 262k | Bon compromis |
| `ministral-14b-latest` (14B) | 262k | Plus puissant que small |

### Code / agents

| Alias | Context | Cas |
|---|---|---|
| `codestral-latest` (codestral-2508) | 256k | Code, FIM |
| `devstral-latest` (devstral-2512) | 262k | Agents code |

### Audio (Voxtral)

| Alias | Capacités |
|---|---|
| `voxtral-small-latest` (voxtral-small-2507) | audio understanding (chat+audio) |
| `voxtral-mini-realtime-latest` | transcription temps réel (streaming) |
| `voxtral-mini-2602` | transcription non-realtime |
| `voxtral-mini-tts-latest` | TTS (text-to-speech) |

### Spécialisés

| Alias | Usage |
|---|---|
| `mistral-ocr-latest` (mistral-ocr-2512) | OCR documents |
| `mistral-embed` (mistral-embed-2312) | Embeddings, 8k context |
| `codestral-embed` | Embeddings code |
| `mistral-moderation-2603` | Modération contenu |

---

## Architecture agentique pour Reality Resonance

L'utilisateur a 1B tokens gratuits — on peut se permettre d'appeler plusieurs modèles spécialisés sans souci.

### Agent 1 — **L'Oracle** (raisonnement profond)
- **Modèle** : `magistral-medium-latest`
- **Quand** : interprétation d'un journal d'intention sur N jours, lecture de patterns dans les synchronicités
- **Prompt système** : framing poétique, refus explicite des claims pseudo-sci, focus sur le sens personnel

### Agent 2 — **Le Confident** (chat principal de l'app)
- **Modèle** : `mistral-medium-latest` (mistral-medium-2508, multimodal vision)
- **Quand** : conversations courantes, accompagnement, reformulation d'intentions
- **Mode multimodal** : peut voir les screenshots de l'app, les photos prises par l'utilisateur

### Agent 3 — **Le Scribe** (transcription voix → texte)
- **Modèle** : `voxtral-mini-realtime-latest` pour streaming, fallback `voxtral-mini-2602`
- **Quand** : utilisateur formule son intention à voix haute pendant le rituel
- **Pourquoi** : capter la **prosodie**, l'hésitation, la spontanéité — la voix porte plus que le texte

### Agent 4 — **Le Souffle** (génération audio mantra)
- **Modèle** : `voxtral-mini-tts-latest`
- **Quand** : génère une "voix de guidage" pour la session, ou prononce le mantra silencieux personnel
- **Param** : voix douce, débit lent

### Agent 5 — **Le Garde-fou** (modération + safety)
- **Modèle** : `mistral-moderation-2603`
- **Quand** : avant d'envoyer toute requête utilisateur à un agent (filtrage), et avant d'afficher toute réponse (vérification)
- **Pourquoi** : éviter les dérives (intentions de nuire à autrui, pensées suicidaires non-redirigées)

### Agent 6 — **L'Indexeur** (recherche dans le journal)
- **Modèle** : `mistral-embed-2312`
- **Quand** : indexation locale de toutes les entrées du journal, recherche sémantique ("est-ce que j'ai déjà formulé une intention similaire ?")

---

## Système agentique — diagramme de flux

```
User text/voice
    ├── [voix] → Voxtral realtime → texte transcrit
    │
    └── [texte] ─┐
                 ├──→ Modération (Agent 5)
                 │       └── refusé → message d'aide
                 │       └── OK
                 │
                 ├──→ Routage par intention :
                 │    ├── intention/journal → Agent 2 (Confident)
                 │    ├── interprétation longue → Agent 1 (Oracle)
                 │    ├── recherche journal → Agent 6 (Indexeur)
                 │    └── retour TTS → Agent 4 (Souffle)
                 │
                 └──→ Modération output (Agent 5)
                         └── stream vers UI (typewriter)
```

---

## Coût & quota

- Free tier Mistral : 1B tokens annoncés à l'utilisateur
- Pricing (référence publique) : varie de 0.04$/Mtok (ministral 3b) à 6$/Mtok (mistral-large)
- Stratégie : utiliser **mistral-medium-latest** par défaut (équilibre coût/qualité), **magistral-medium** uniquement pour les analyses mensuelles (1-2 fois par mois), **ministral-3b** pour les routages/classifications internes (10x moins cher)

---

## Format des requêtes (référence)

### Chat completion (REST)

```http
POST /v1/chat/completions HTTP/1.1
Host: api.mistral.ai
Authorization: Bearer ${MISTRAL_API_KEY}
Content-Type: application/json

{
  "model": "mistral-medium-latest",
  "messages": [
    {"role": "system", "content": "Tu es la Sphère, une présence bienveillante..."},
    {"role": "user", "content": "J'aimerais formuler une intention sur ma carrière"}
  ],
  "temperature": 0.7,
  "max_tokens": 1024,
  "stream": true
}
```

### Sécurité côté client iOS

- ⚠️ **JAMAIS** embarquer la clé en clair dans le bundle iOS
- Option A : l'utilisateur saisit sa propre clé (stockée en Keychain) — c'est le mode du MVP
- Option B (v2) : proxy backend (Cloudflare Worker / Fly.io) qui rate-limit par utilisateur et masque la clé

**Décision MVP** : Option A. L'écran d'onboarding demande à l'utilisateur sa clé Mistral, l'app la stocke dans le **Keychain iOS** avec attribut `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`.

---

## ÉTAT REPRISE

Phase 4a complète. Prochaine étape : Phase 4b (architecture app iOS + design).
