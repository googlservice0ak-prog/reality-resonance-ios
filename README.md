# Reality Resonance

> An iOS app that uses every emitter and receiver of the iPhone — radio, optical, acoustic, magnetic, inertial, haptic — to support a daily practice of intention, coherent breathing, and reality co-creation.

Built with SwiftUI and the Liquid Glass design system (iOS 26+ with graceful fallback to iOS 17).
Sideload-friendly: GitHub Actions produces an unsigned `.ipa` you can sign for 7 days with [Sideloadly](https://sideloadly.io/) and your free Apple ID.

---

## Vision

The iPhone is a dense bundle of antennas, sensors, transducers and projectors. Most apps use one or two. This one uses them as a coherent instrument for the only thing all of them have in common: they exchange waves with the world.

Five surfaces of practice:

| Tab | What it does | Hardware used |
|---|---|---|
| **Ritual** | Guided 5-stage session: anchor → coherence → frequency → intention → release | Accelerometer, gyro, camera (HRV via PPG), speaker, screen, Taptic, mic, NFC (optional) |
| **Oracle** | Tirage RNG-quantique pour une question d'intention, avec statistique cumulée à la PEAR | `SecRandomCopyBytes` XOR microphone noise |
| **Field** | Visualisation temps réel du champ magnétique, pression, mouvement | Magnétomètre, baromètre, accéléromètre |
| **Journal** | Journal d'intentions et de synchronicités, recherche sémantique | SwiftData + Mistral embeddings |
| **Sphère** | Chat avec un agent IA Mistral multi-modèles | Réseau, Voxtral (audio) |

## Status — early scaffolding

This first cut compiles, ships the five-tab structure, and wires up:
- Liquid Glass theme helpers (with `iOS < 26` fallback to ultraThinMaterial)
- All sensor services (CoreMotion, CoreLocation, CoreBluetooth, CoreNFC, CoreHaptics)
- Audio engine with tone generator (Solfeggio, binaural, isochronic, Schumann 7.83 Hz)
- HRV analyzer (PPG via rear camera)
- Mistral HTTP client with multi-agent router
- Keychain-stored API key
- SwiftData persistence schema

UI flows are functional skeletons; visualizations and IA personality work is iterative. See `mission/` (kept in the parent Devin workspace) for the full research and rationale.

## Build & install (sideload workflow)

### On every push to `main`
1. The workflow `.github/workflows/build-ipa.yml` runs on a `macos-latest` runner
2. It installs [XcodeGen](https://github.com/yonki/XcodeGen), regenerates `RealityResonance.xcodeproj` from `project.yml`
3. Archives the app **without signing** (`CODE_SIGNING_ALLOWED=NO`)
4. Wraps `RealityResonance.app` into `Payload/` and zips it to `RealityResonance-unsigned.ipa`
5. Uploads the IPA as a workflow artifact

### On your Mac/PC
1. Open the latest successful workflow run on the **Actions** tab
2. Download the artifact `RealityResonance-unsigned-ipa`
3. Plug your iPhone via USB
4. Open Sideloadly, sign in with your Apple ID
5. Drag the `.ipa` into Sideloadly, click **Start**
6. On your iPhone: **Settings → General → VPN & Device Management** → trust your developer certificate
7. Launch the app — valid for 7 days

### Local build (optional, requires Xcode 16+)
```bash
brew install xcodegen
xcodegen generate
open RealityResonance.xcodeproj
```

## Bring-your-own Mistral key

The app expects a Mistral API key on first launch. It's stored in the iOS Keychain (`kSecAttrAccessibleWhenUnlockedThisDeviceOnly`) and used only to talk to `api.mistral.ai`. The key never leaves the device except in HTTPS requests to Mistral.

Get a key: https://console.mistral.ai/api-keys (free tier offers a generous monthly token allowance).

## License

MIT.
