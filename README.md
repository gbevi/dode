<p align="center">
  <img src="docs/logo.png" alt="DôDe" width="420">
</p>

<p align="center">
  <img src="docs/app-icon.png" alt="ícone do DôDe" width="120">
</p>

<p align="center"><em>Um Tamagotchi de foco. Você estuda, o <strong>dôde</strong> vive.</em></p>

---

DôDe é um app mobile de **foco/estudo gamificado**, com arte desenhada à mão (SVG) e uma vibe *cozy*. Mistura três ideias que já funcionam muito bem juntas:

- **Forest** — você "investe" tempo de foco; sair durante a sessão tem consequência.
- **Tamagotchi** — um bichinho (o *dôde*) que reage ao seu comportamento.
- **Animal Crossing** — você gasta a moeda ganha pra comprar coisas na lojinha e melhorar a casa.

## Loop de jogo

1. Você inicia uma **sessão de foco** (ex: 25 min).
2. Enquanto foca, o app te incentiva a não sair (e, mais pra frente, **bloqueia apps distratores**).
3. **Completou** → ganha **moedas** e o dôde fica feliz.
4. **Abandonou** (saiu do app) → sem recompensa e o dôde fica triste.
5. Gasta as moedas na **lojinha** → móveis, decoração, melhorias da **casa** do dôde.

## "Bloquear o celular" — a parte honesta

Nenhum sistema mobile deixa um app literalmente prender o usuário. Então o DôDe trabalha em camadas:

- **Soft (coração do jogo):** o app detecta quando você sai durante a sessão e aplica a consequência. Funciona sempre, aprovado nas lojas.
- **Bloqueio ativo (iOS):** via **Screen Time / FamilyControls**, dá pra bloquear apps distratores durante o foco.
- **Modo blindado:** com **Acesso Guiado** ligado, o cadeado é total — só dá pra descansar a tela.

## Stack

| Camada | Escolha |
|---|---|
| Plataforma | **iOS primeiro** (Android depois) |
| Linguagem | **Swift 6** |
| UI | **SwiftUI** (piso iOS 17) |
| Núcleo / regras | **`DodeKit`** — Swift Package puro, sem UI, testável no terminal |
| Persistência | SwiftData (planejado) |
| Bloqueio ativo | Screen Time (FamilyControls + ManagedSettings + DeviceActivity) |
| Arte | SVG desenhado à mão → vetor *template* no Asset Catalog |
| Fontes | Shantell Sans (títulos) · Fredoka (números) · SF Rounded (corpo) |

Paleta duotônica reversível: `#5A544E` (fundo) e `#D6CABA` (traço) — invertem entre tema escuro e claro.

## Status

🚧 **Fundação.** O que já existe:

- **`DodeKit`** — domínio do jogo (dôde, sessão de foco, carteira, recompensa) + 1º caso de uso, com verificação passando.
- **App iOS (SwiftUI)** rodando no simulador, com **36 desenhos** importados e organizados, fontes e ícone do app prontos.
- Pipeline de arte: Figma → SVG → Asset Catalog (vetores recoloríveis por tema).

## Estrutura

```
dode/
├── Package.swift              # núcleo DodeKit (SPM)
├── Sources/
│   ├── DodeKit/               # Domain + Application (regras puras)
│   └── DodeKitSelfCheck/      # verificação do núcleo via CLI
├── DodeApp/                   # app iOS (SwiftUI)
│   ├── Sources/               # App, telas, tema, catálogo de arte
│   └── Resources/             # fontes + Assets.xcassets (arte organizada)
├── art/source/                # SVGs originais, por categoria
├── project.yml                # config do projeto (XcodeGen)
└── docs/                      # logo, ícone
```

## Como rodar

**Núcleo (só precisa do toolchain do Swift):**

```bash
swift run DodeKitSelfCheck
```

**App iOS (precisa do Xcode):**

```bash
xcodegen generate            # gera DodeApp.xcodeproj a partir do project.yml
open DodeApp.xcodeproj        # depois é só dar Run (▶) no simulador
```

## Roadmap

- [x] Núcleo `DodeKit` + verificação
- [x] Pipeline de arte (36 SVGs organizados) + fontes + ícone
- [ ] Casos de uso restantes (iniciar/abandonar sessão, comprar item, decorar casa)
- [ ] Persistência (SwiftData)
- [ ] Telas: Home (dôde + casa), Foco, Lojinha, Decorar
- [ ] Bloqueio soft (ciclo de vida) + ativo (Screen Time)
- [ ] Animação do dôde levantando

---

<sub>Arte e conceito por Gabriel. Fontes: Shantell Sans e Fredoka (OFL).</sub>
