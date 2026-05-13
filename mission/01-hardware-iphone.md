# Phase 1 — Émetteurs et récepteurs de l'iPhone

> Inventaire exhaustif des composants physiques de l'iPhone qui émettent ou reçoivent une onde/un signal, et de ce que iOS expose réellement via API publique (compatible sideloading sans Apple Developer Program payant).

---

## Légende d'accessibilité

- ✅ **PUBLIC** — API publique iOS, accessible sans entitlement payant, fonctionne en sideload
- ⚠️ **ENTITLEMENT** — API publique mais nécessite un entitlement spécifique. La plupart sont gratuits avec un compte Apple ID (Personal Team) ; certains nécessitent l'Apple Developer Program ($99/an).
- 🔒 **PRIVÉ / BLOQUÉ** — API privée ou inaccessible dans le sandbox iOS, pas utilisable

---

## 1. Émetteurs et récepteurs RADIO (RF)

### 1.1 Cellular (modem 5G/4G)
- **Bandes** : Sub-6 GHz (toutes), mmWave 24-40 GHz (iPhones US)
- **Émet** : signaux 3GPP vers tours cellulaires (CDMA, LTE, 5G NR)
- **Reçoit** : downlink cellular
- **API iOS** : 🔒 Aucun accès au baseband. Public API limitée à `CTTelephonyNetworkInfo` (opérateur, type radio actif), `Network.framework` (sockets TCP/UDP, sans contrôle radio bas niveau).
- **Verdict** : pas exploitable pour notre app (impossible de moduler/lire le RF brut).

### 1.2 Wi-Fi (radio 2.4 / 5 / 6 GHz selon modèle)
- **Wi-Fi 6 / 6E** (iPhone 12+ / 15 Pro+), **Wi-Fi 7** (iPhone 17 Pro)
- **Émet/reçoit** : trames 802.11
- **API iOS** :
  - ✅ `NEHotspotConfiguration` — config réseau (limité)
  - ✅ `Network.framework` — sockets TCP/UDP/QUIC (couche L4+)
  - ✅ `NWPathMonitor` — état de connexion
  - ⚠️ `NEHotspotHelper` — scan SSID environnant, **requiert un entitlement spécifique fourni par Apple sur demande** (pas accessible en sideload free)
  - ✅ `MFi`/`Multipeer Connectivity` — communication ad-hoc P2P entre iPhones (utilise Wi-Fi + Bluetooth en couche basse)
- **Verdict** : utilisable via couche L4+ et Multipeer Connectivity. Pas d'accès au RSSI ambiant des autres réseaux.

### 1.3 Bluetooth (2.4 GHz) / Bluetooth LE
- **Bluetooth 5.3** (iPhone 13+), **5.4** (iPhone 16)
- **Émet/reçoit** : BLE advertising, GATT
- **API iOS** :
  - ✅ `CoreBluetooth` — Central et Peripheral. Scan d'avertissements BLE environnants (UUID, RSSI, données manufacturer). **Très utilisable.**
  - L'iPhone peut **agir comme balise BLE** (CBPeripheralManager) et émettre des advertisements custom.
- **Verdict** : ✅ **EXPLOITABLE À FOND**. On peut émettre un signal BLE custom (UUID = "intention encodée") et scanner le bruit BLE ambiant comme "champ de signal".

### 1.4 Ultra-Wideband (UWB) — chip U1 / U2
- **U1** : iPhone 11+ ; **U2** : iPhone 15+ (3.1–10.6 GHz, IEEE 802.15.4z)
- **Émet/reçoit** : impulsions UWB pour localisation précise
- **API iOS** :
  - ✅ `NearbyInteraction` (iOS 14+) — distance + direction vers un autre appareil UWB (AirTag, Apple Watch, autre iPhone). Précision centimétrique.
  - 🔒 Pas d'accès raw aux signaux UWB ni à un mode "scan" UWB passif.
- **Verdict** : utilisable pour interactions iPhone-à-iPhone uniquement.

### 1.5 NFC (13.56 MHz)
- **Émet/reçoit** : champ électromagnétique très courte portée
- **API iOS** :
  - ✅ `CoreNFC` — **lecture** NDEF, ISO 7816, ISO 15693, FeliCa, MIFARE (iPhone 7+, lecture en arrière-plan iPhone XS+)
  - ✅ **Écriture** NDEF (depuis iOS 13, iPhone 7+)
  - 🔒 Mode "card emulation" : seulement pour Apple Pay / wallets (NFC Secure Element), pas accessible par app tierce
- **Verdict** : on peut **scanner et écrire** des tags NFC physiques ("ancrer une intention" sur un tag).

### 1.6 GPS / GNSS
- GPS L1+L5, GLONASS, Galileo, BeiDou (selon modèle)
- **Reçoit uniquement** (récepteur passif des satellites)
- **API iOS** : ✅ `CoreLocation` — position, vitesse, cap, altitude
- **Verdict** : ✅ EXPLOITABLE — coordonnées précises = "ancrage spatial" de l'intention.

---

## 2. Émetteurs et récepteurs OPTIQUES

### 2.1 Caméras arrière
- Wide + UltraWide (tous), Telephoto (Pro), 48MP main (15+)
- **Reçoit** : lumière visible 400-700 nm
- **API iOS** :
  - ✅ `AVFoundation` (`AVCaptureSession`) — accès raw aux frames, contrôle exposition/ISO/focus
  - ✅ `Vision` framework — détection objets, texte (OCR), QR codes, codes barres, visages, poses
  - ✅ Lecture du **flicker** / variations subtiles de luminosité (utile pour HRV par photopléthysmographie)
- **Verdict** : ✅ EXPLOITABLE — la caméra peut servir de **récepteur biométrique** (HRV via la pulpe du doigt sur l'objectif).

### 2.2 LiDAR (iPhone 12 Pro+, Pro Max only)
- Émetteur laser invisible (~940 nm) + récepteur Time-of-Flight
- **Émet/reçoit** : impulsions laser, mesure de distance/profondeur
- **API iOS** :
  - ✅ `ARKit` — `sceneDepth` via `ARWorldTrackingConfiguration`. Donne `depthMap` (CVPixelBuffer Float32, distance en mètres) + `confidenceMap`
  - ✅ `ARMeshAnchor` — reconstruction 3D du monde environnant
- **Verdict** : ✅ EXPLOITABLE (modèles Pro uniquement) — "carte de profondeur" de l'environnement = visualisation 3D des "champs" autour de l'utilisateur.

### 2.3 TrueDepth caméra avant + dot projector (Face ID)
- Émet ~30 000 points infrarouges (940 nm) + caméra IR + caméra RGB
- **API iOS** :
  - ✅ `AVDepthData` via `AVFoundation` — depth map de la scène frontale (visage)
  - ✅ `ARFaceTrackingConfiguration` — 52 blendshapes du visage en temps réel
  - 🔒 Pas d'accès au dot projector directement, mais on a la profondeur résultante
- **Verdict** : ✅ EXPLOITABLE — micro-expressions du visage = "feedback de l'inconscient" pendant un rituel.

### 2.4 Flash LED (lumière visible blanche)
- **Émet** : lumière blanche, puissance variable
- **API iOS** :
  - ✅ `AVCaptureDevice.torchMode` — on/off + niveau
  - ✅ Possible de moduler à basse fréquence (Hz) pour stimulation lumineuse (flicker)
- **Verdict** : ✅ EXPLOITABLE — émetteur de lumière modulée (entrainment via flicker, fréquence alpha 8-12 Hz par ex.).

### 2.5 Écran OLED
- **Émet** : lumière RGB modulable pixel par pixel, jusqu'à 120 Hz (ProMotion sur Pro)
- **API iOS** : ✅ SwiftUI/Metal — n'importe quel pattern visuel, n'importe quelle fréquence < refresh rate
- **Verdict** : ✅ EXPLOITABLE — émetteur visuel principal (mandala animé, flicker, cymatique visuelle, pattern brainwave entrainment).

### 2.6 Capteur de luminosité ambiante
- **Reçoit** : intensité lumineuse environnante (lux)
- **API iOS** : 🔒 pas d'API publique directe en valeur lux brute. Indirectement via `UIScreen.brightness` (qui s'adapte), ou via la caméra (exposition).
- **Verdict** : utilisable indirectement via caméra.

---

## 3. Émetteurs et récepteurs ACOUSTIQUES

### 3.1 Haut-parleurs (transducteurs)
- **Émet** : son 20 Hz – ~20 kHz (limite physique), parfois jusqu'à ~22 kHz
- **API iOS** :
  - ✅ `AVAudioEngine` — synthèse temps réel, mixage de plusieurs sources
  - ✅ `AVTonePlayerUnit`, génération sinusoïde, binauraux (canaux L/R fréquences différentes), bruit blanc/rose/brun
  - ✅ Spatial Audio via `PHASE` framework
- **Verdict** : ✅ **EXPLOITABLE À FOND** — émetteur de fréquences (Solfeggio, binauraux, isochroniques, ultrasonique ~20 kHz, noise pour cymatique).

### 3.2 Microphones (3 sur la plupart des iPhones)
- **Reçoit** : son 20 Hz – ~24 kHz (Nyquist à 48 kHz sample rate)
- **API iOS** :
  - ✅ `AVAudioRecorder` / `AVAudioEngine.inputNode` — capture raw PCM
  - ✅ FFT possible via `Accelerate.vDSP` — analyse spectrale temps réel
  - ✅ Peut capter ultrason (jusqu'à ~22 kHz pratique)
- **Verdict** : ✅ EXPLOITABLE — récepteur audio + analyse spectrale (Schumann basses fréq nope car trop bas pour ce mic, mais détection de patterns environnementaux oui).

---

## 4. Émetteurs et récepteurs MAGNÉTIQUES / INERTIELS

### 4.1 Magnétomètre 3-axes
- **Reçoit** : champ magnétique en µT sur X/Y/Z
- **API iOS** :
  - ✅ `CMMotionManager.startMagnetometerUpdates` — données brutes (non calibrées)
  - ✅ `CMMotionManager.startDeviceMotionUpdates(using:.xMagneticNorthZVertical)` — données calibrées
  - Sample rate jusqu'à 100 Hz
- **Verdict** : ✅ EXPLOITABLE — **détection des anomalies du champ magnétique terrestre + champs ambiants**. Pertinent pour "champ d'intention" (Global Consciousness Project).

### 4.2 Accéléromètre 3-axes
- **Reçoit** : accélération linéaire X/Y/Z (g)
- **API iOS** : ✅ `CMMotionManager.startAccelerometerUpdates` jusqu'à 100 Hz
- **Verdict** : ✅ EXPLOITABLE — micro-mouvements involontaires (idéomoteur, sway corporel pendant méditation = biomarqueur de relaxation).

### 4.3 Gyroscope 3-axes
- **Reçoit** : vitesse angulaire X/Y/Z (rad/s)
- **API iOS** : ✅ `CMMotionManager.startGyroUpdates` jusqu'à 100 Hz
- **Verdict** : ✅ EXPLOITABLE (couplé accéléro).

### 4.4 Baromètre / altimètre
- **Reçoit** : pression atmosphérique (kPa)
- **API iOS** : ✅ `CMAltimeter` (iPhone 6+)
- **Verdict** : ✅ EXPLOITABLE — micro-variations de pression atmosphérique = "respiration de l'environnement" (signal psi historique selon Radin).

---

## 5. Émetteurs et récepteurs HAPTIQUES / THERMIQUES

### 5.1 Taptic Engine (vibration linéaire)
- **Émet** : vibrations à fréquences contrôlées (~80-230 Hz utile)
- **API iOS** :
  - ✅ `CoreHaptics` (`CHHapticEngine`, `CHHapticPattern`) — synthèse précise d'événements + courbes continues
  - ✅ AHAP files (JSON) pour patterns complexes
- **Verdict** : ✅ EXPLOITABLE — émetteur tactile de patterns d'intention (rituel par toucher).

### 5.2 Capteurs de température / proximité
- **Reçoit** : température de la batterie, capteur de proximité IR (cache la face avant)
- **API iOS** : ✅ `UIDevice.proximityState` (mais binaire, pas brut)
- **Verdict** : exploitable de manière limitée pour détecter le téléphone sur l'oreille.

---

## 6. Sortie de la Phase 1 — récap pour l'app

### Matrice émetteur × intention

| Émetteur | Type | Modulable | Usage dans l'app |
|---|---|---|---|
| Haut-parleur | Audio 20 Hz-22 kHz | Oui (CoreAudio) | Solfeggio, binauraux, ultrason, mantras générés |
| Écran OLED | Lumière RGB 120 Hz | Oui (Metal/SwiftUI) | Mandala dynamique, flicker entrainment, cymatique visuelle |
| Flash LED | Lumière blanche | Modulation lente | Stimulation lumineuse (Lucia-like rituel) |
| Taptic | Vibration ~150 Hz | Oui (CoreHaptics) | Pattern tactile d'intention (ancrage corporel) |
| Bluetooth LE | Onde 2.4 GHz | UUID + data | Émission d'une "balise d'intention" dans l'environnement |
| NFC | 13.56 MHz | NDEF write | "Sceller" une intention sur un tag physique |
| Réseau (Wi-Fi/cellular) | TCP/UDP | n/a | Appel Mistral API, sync intention vers cloud |

### Matrice récepteur × signal

| Récepteur | Mesure | Usage dans l'app |
|---|---|---|
| Caméra arrière | Lumière + flicker pulpe doigt | **HRV (heart rate variability)** = état de cohérence cardiaque |
| TrueDepth | Visage 3D + micro-expressions | Feedback inconscient pendant méditation |
| LiDAR (Pro) | Depth map env | Visualisation 3D des "champs" autour |
| Magnétomètre | Champ EM ambiant µT | **Détection d'anomalies** (signal d'environnement) |
| Accéléromètre + gyro | Mouvement | Sway corporel, stabilité posturale |
| Baromètre | Pression kPa | Respiration de l'environnement |
| Micro | Audio + FFT | Bruit ambiant, son du corps (respiration, voix) |
| GPS | Coords + cap | Ancrage géo de l'intention |
| BLE scan | UUID + RSSI env | "Champ" de signaux BLE autour |

### Limitations majeures (sideload Personal Team)

- Pas d'accès à : modem cellular raw, baseband, signaux UWB scanner passif, NFC card emulation, capteur lumière brut (lux), capteurs de la puce R2/Vision Pro.
- Entitlements payants/Apple-approval requis : HotspotHelper, HomeKit Secure Video, HealthKit clinical types, NFC FeliCa Plus, certains MFi.
- **Tout le reste de cette doc est exploitable en sideload free Personal Team.**

---

## ÉTAT REPRISE

Phase 1 complète. Prochaine étape : Phase 2 (science des ondes / conscience).
