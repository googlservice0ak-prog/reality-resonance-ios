# Phase 4b — Architecture iOS de l'app "Reality Resonance"

---

## Stack

- **iOS 17.0+** minimum (Liquid Glass natif sur iOS 26+ avec fallback gracieux sur 17-25)
- **Swift 5.9+ / Swift 6 ready**
- **SwiftUI** comme framework principal, UIKit ponctuel (caméra)
- **Frameworks Apple** :
  - SwiftUI, Combine
  - AVFoundation (audio + caméra)
  - CoreMotion (accéléro/gyro/magnéto/baro)
  - CoreLocation (GPS)
  - CoreBluetooth (BLE central + peripheral)
  - CoreNFC (lecture + écriture NDEF)
  - CoreHaptics (Taptic Engine)
  - ARKit (LiDAR pour modèles Pro)
  - Vision (détection de visage pendant le rituel)
  - Accelerate (FFT pour HRV et analyse audio)
  - LocalAuthentication (Face ID au lancement de l'app)
  - Keychain Services (stockage clé Mistral)
- **Tiers** : aucune dépendance externe pour le MVP (réduire surface d'attaque, simplifier sideload)

## Structure du projet Xcode

```
RealityResonance/
├── RealityResonance.xcodeproj
├── RealityResonance/
│   ├── App/
│   │   ├── RealityResonanceApp.swift          # @main, App protocol
│   │   ├── RootView.swift                      # TabView racine
│   │   └── AppState.swift                      # ObservableObject global
│   ├── Theme/
│   │   ├── LiquidGlass.swift                   # ViewModifiers (avec fallback)
│   │   ├── Colors.swift                        # palette
│   │   ├── Typography.swift
│   │   └── Animations.swift
│   ├── Features/
│   │   ├── Ritual/                             # flux principal 5 étapes
│   │   │   ├── RitualView.swift
│   │   │   ├── RitualViewModel.swift
│   │   │   ├── Stages/
│   │   │   │   ├── AnchorStage.swift           # motion stability
│   │   │   │   ├── CoherenceStage.swift        # HRV via camera
│   │   │   │   ├── FrequencyStage.swift        # solfeggio + cymatic
│   │   │   │   ├── IntentionStage.swift        # voice/text + NFC
│   │   │   │   └── ReleaseStage.swift          # haptic fade
│   │   ├── Oracle/
│   │   │   ├── OracleView.swift                # RNG-based intention
│   │   │   ├── OracleEngine.swift              # bits, stats
│   │   │   └── OracleHistoryView.swift
│   │   ├── Field/
│   │   │   ├── FieldView.swift                 # magnéto + baro + accel viz
│   │   │   └── FieldRenderer.swift             # Metal/Canvas
│   │   ├── Journal/
│   │   │   ├── JournalView.swift
│   │   │   ├── JournalEntry.swift              # model
│   │   │   ├── JournalStore.swift              # SwiftData
│   │   │   └── SynchronicityView.swift
│   │   ├── Sphere/                             # IA chat
│   │   │   ├── SphereView.swift
│   │   │   └── SphereViewModel.swift
│   │   └── Onboarding/
│   │       ├── OnboardingView.swift
│   │       └── MistralKeySetupView.swift
│   ├── Services/
│   │   ├── Sensors/
│   │   │   ├── MotionService.swift             # CMMotionManager wrapper
│   │   │   ├── LocationService.swift
│   │   │   ├── BluetoothService.swift          # CBCentral + CBPeripheral
│   │   │   ├── NFCService.swift
│   │   │   └── HapticService.swift
│   │   ├── Audio/
│   │   │   ├── AudioEngine.swift               # AVAudioEngine wrapper
│   │   │   ├── ToneGenerator.swift             # sinusoids, binaural, isochronic
│   │   │   ├── BreathMetronome.swift           # 0.1 Hz coherent breathing
│   │   │   └── FFTAnalyzer.swift               # mic FFT via Accelerate
│   │   ├── Camera/
│   │   │   ├── CameraService.swift             # AVCaptureSession
│   │   │   ├── HRVAnalyzer.swift               # PPG from red channel
│   │   │   └── DepthService.swift              # ARKit depth (LiDAR)
│   │   ├── AI/
│   │   │   ├── MistralClient.swift             # HTTP wrapper
│   │   │   ├── AgentRouter.swift               # which agent for which query
│   │   │   ├── AgentOracle.swift
│   │   │   ├── AgentConfidant.swift
│   │   │   ├── AgentScribe.swift               # Voxtral
│   │   │   ├── AgentBreath.swift               # TTS
│   │   │   ├── AgentGuardian.swift             # moderation
│   │   │   └── AgentIndexer.swift              # embeddings + search
│   │   └── Random/
│   │       └── QuantumStyleRNG.swift           # SecRandomCopyBytes + mic noise XOR
│   ├── Persistence/
│   │   ├── KeychainStore.swift                 # Mistral key
│   │   └── SwiftDataSchema.swift               # JournalEntry, RitualSession, OracleAttempt
│   ├── Utils/
│   │   ├── Logger.swift
│   │   └── HapticPatterns.swift                # AHAP files loader
│   └── Resources/
│       ├── Assets.xcassets/
│       ├── Haptics/                            # AHAP JSON patterns
│       │   ├── anchor.ahap
│       │   ├── coherence.ahap
│       │   └── release.ahap
│       └── Localizable.xcstrings               # FR (primary), EN
└── RealityResonance/Info.plist                 # ou Info plist en build settings
```

## Modèles de données (SwiftData)

```swift
@Model
final class JournalEntry {
    var id: UUID
    var date: Date
    var kind: EntryKind            // .intention, .synchronicity, .insight
    var bodyText: String
    var voiceTranscript: String?
    var voiceAudioURL: URL?
    var location: CLLocationCoordinate2D?
    var nfcTagUID: String?
    var linkedRitualSession: RitualSession?
}

@Model
final class RitualSession {
    var id: UUID
    var startedAt: Date
    var endedAt: Date?
    var coherenceScore: Double?     // 0-1
    var avgHRV: Double?              // RMSSD ms
    var frequencyHz: Double?
    var intentionEntry: JournalEntry?
    var releaseCompleted: Bool
}

@Model
final class OracleAttempt {
    var id: UUID
    var date: Date
    var question: String
    var direction: OracleDirection  // .yes, .no
    var bitsCount: Int
    var positiveBits: Int
    var zScore: Double
}
```

## Liquid Glass — design tokens

iOS 26+ → APIs natives :
- `.glassEffect(_:in:)`
- `.glassEffectUnion(id:namespace:)`
- `.buttonStyle(.glass)` / `.glassProminent`
- `GlassEffectContainer`
- `ToolbarSpacer`, nouvelles barres
- `.glassBackgroundEffect()` sur views

iOS 17-25 → fallback :
- `.background(.ultraThinMaterial)` ou `.regularMaterial`
- `.clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))`
- subtile bordure : `.overlay(RoundedRectangle(...).strokeBorder(.white.opacity(0.15)))`
- shadow douce

Helper centralisé `Theme/LiquidGlass.swift` :

```swift
extension View {
    @ViewBuilder
    func liquidGlass(cornerRadius: CGFloat = 24) -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(.regular, in: .rect(cornerRadius: cornerRadius))
        } else {
            self
                .background(.ultraThinMaterial,
                           in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(.white.opacity(0.12), lineWidth: 0.5)
                )
        }
    }
}
```

## Palette

- Fond : noir profond `#050510` à indigo nuit `#0F0F25` (gradient subtil animé)
- Glass tint : blanc 8% opacité
- Accents :
  - Or pâle `#E8C77E` — sacré, doré
  - Cyan luminescent `#7FD8E8` — eau, fluide
  - Magenta soft `#D88BCB` — émotion
- Typographie : SF Pro Display (system), poids légers/moyens, kerning généreux

## Permissions (Info.plist usage descriptions)

- `NSCameraUsageDescription` — "Pour mesurer la cohérence cardiaque via la pulpe du doigt"
- `NSMicrophoneUsageDescription` — "Pour transcrire ta voix et analyser l'environnement sonore"
- `NSMotionUsageDescription` — "Pour ancrer la session dans ton corps"
- `NSLocationWhenInUseUsageDescription` — "Pour ancrer géographiquement ton intention"
- `NSBluetoothAlwaysUsageDescription` — "Pour émettre une balise d'intention BLE et capter l'environnement"
- `NFCReaderUsageDescription` — "Pour sceller ton intention sur un tag NFC"
- `NSFaceIDUsageDescription` — "Pour déverrouiller ton journal d'intention"

## CI / Build — GitHub Actions

Workflow `.github/workflows/build-ipa.yml` :
- runner `macos-latest`
- Xcode 16+ via `xcode-select`
- `xcodebuild archive` avec `CODE_SIGNING_ALLOWED=NO`
- Extraire `.app` du `.xcarchive`, créer dossier `Payload/`, zipper en `.ipa`
- `actions/upload-artifact@v4` pour récupérer le `.ipa` non signé
- Trigger : push sur main + manuel `workflow_dispatch` + sur tags

L'utilisateur télécharge l'artefact depuis l'onglet "Actions" du repo, puis le passe à Sideloadly avec son Apple ID → signature 7 jours → installation.

## ÉTAT REPRISE

Phase 4b complète. Prochaine étape : Phase 4c (création du repo + implémentation).
