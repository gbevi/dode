# CLAUDE.md — DôDe

Guia técnico do projeto. Visão de produto e loop de jogo estão no [README.md](README.md).

## O que é

App mobile de foco/estudo gamificado (estilo Forest + Tamagotchi + Animal Crossing). Personagem = **dôde**. Foco completado → moedas → lojinha → melhorias na casa. Arte desenhada à mão em SVG.

## Decisões de stack (log)

| Decisão | Escolha | Motivo |
|---|---|---|
| Plataforma | iOS primeiro | Bloqueio ativo só existe nativo no iOS (Screen Time). Android/Kotlin depois. |
| Linguagem | Swift 6 | Nativo iOS. |
| UI | SwiftUI, piso **iOS 17** | iOS 17 libera `@Observable` (Observation) e **SwiftData**, e cobre praticamente toda a base ativa. Pode subir pra 18+ se quiser só o mais novo. |
| Núcleo | Swift Package `DodeKit` (puro) | Domínio sem UI = testável no terminal (`swift test`), independente de Xcode/iOS. É onde mora SOLID/DDD. |
| Persistência | SwiftData | Moderno, integra com SwiftUI. Fica na **infra**, atrás de protocolos de repositório. |
| Bloqueio | soft (MVP) + ativo cedo | Ver seção abaixo. |

## Arquitetura (Clean / DDD)

Dependências apontam pra dentro: **Apresentação → Aplicação → Domínio**. Infra implementa protocolos definidos na Aplicação.

```
DodeKit (Swift Package, puro — sem import de SwiftUI/UIKit)
├── Domain/         entidades + value objects + regras (Coins, Mood, Dode, FocusSession, Wallet, RewardPolicy)
└── Application/    casos de uso (CompleteFocusSessionUseCase…) + protocolos de repositório

DodeApp (futuro, precisa de Xcode)
├── Presentation/   telas SwiftUI + view models (@Observable)
├── Infrastructure/ SwiftData (repositórios), observer de ciclo de vida, notificações, adapter de Screen Time
└── App/            composition root (injeção de dependências)
```

- **Domain** é Swift puro (só Foundation). Nada de framework de UI ou persistência aqui.
- **Casos de uso** orquestram o domínio e dependem de **protocolos** de repositório (DIP). Em teste usamos implementações in-memory.
- **Value objects** garantem invariantes (ex.: `Coins` não pode ser negativa).

## Comandos

```bash
swift build                  # compila o núcleo DodeKit
swift run DodeKitSelfCheck   # roda a verificação do domínio/aplicação
```

> **Por que não `swift test`?** As Command Line Tools não trazem `XCTest` nem
> `Testing` (só vêm com o Xcode completo). Enquanto isso, a suíte roda como um
> executável de auto-verificação (`Sources/DodeKitSelfCheck`). O arquivo XCTest
> canônico já existe em `Tests/DodeKitTests/` — quando o Xcode estiver instalado,
> reative o `.testTarget` no `Package.swift` e use `swift test`.

## Pré-requisitos

- **Toolchain Swift** — ✅ já instalado (Command Line Tools, Swift 6.2).
- **Xcode completo** — ❌ ainda NÃO instalado. **Necessário** para: compilar/rodar o app SwiftUI, simulador, SwiftData no app, e qualquer API de Screen Time. Instale pela App Store (ou `xcodes`). Depois: `sudo xcode-select -s /Applications/Xcode.app`.

## Feature de bloqueio no iOS

**1. Soft (MVP):** observar `@Environment(\.scenePhase)`. Se for pra `.background`/`.inactive` com sessão ativa → marca a sessão como abandonada (`FocusSession.abandon()`), dôde fica triste, agenda notificação local ("o dôde sente sua falta"). Tudo isso é lógica que já vive no `DodeKit`; a casca SwiftUI só dispara.

**2. Ativo (cedo, conforme combinado):** bloquear *outros apps* durante a sessão.
- `FamilyControls` → pedir autorização (`AuthorizationCenter.shared.requestAuthorization(for: .individual)`) e `FamilyActivityPicker` pro usuário escolher o que bloquear.
- `ManagedSettings` → `ManagedSettingsStore().shield.applications` aplica o bloqueio.
- `DeviceActivity` → extensão `DeviceActivityMonitor` liga/desliga o shield no início/fim da sessão.
- **Gates a lembrar:** precisa do **Family Controls entitlement** (para distribuição na App Store, requer aprovação da Apple via formulário); precisa de um **App Group** pra compartilhar estado entre app e extensão; e de um target de **app extension** (DeviceActivityMonitor).
- Tudo isso fica atrás de um protocolo `AppBlocker` na Aplicação; impl. soft (no-op) primeiro, impl. Screen Time depois.

## Convenções

- Tipos em inglês (convenção Swift); termo de domínio "Dode" preservado. Comentários em pt-BR.
- Regras de negócio **só** no `DodeKit`. A camada SwiftUI não decide recompensa, humor, preço etc.
- Novas regras entram via TDD: teste no `DodeKitTests` primeiro.
- SOLID na prática: estratégias plugáveis via protocolo (ex.: `RewardPolicy`), dependências por protocolo.

## Evolução conhecida

- **Repositórios async:** hoje os protocolos de repositório são **síncronos** (simplicidade na fundação). Quando entrar SwiftData, vamos torná-los `async` (e os casos de uso também). Mudança planejada, não esquecer.
- **Projeto Xcode:** quando o Xcode chegar, gerar o `.xcodeproj` de forma reprodutível com **XcodeGen** (`project.yml` versionado) em vez de configurar na mão.

## Decisões em aberto

- **Render de SVG no iOS** (SwiftUI não lê SVG nativamente). Opções:
  - Estático (móveis/casa/UI): converter SVG → **PDF vetorial** no Asset Catalog ("Preserve Vector Data"). Zero dependência, escala perfeito. *(recomendado pra arte estática)*
  - Manter SVG: lib **`SVGView`** (renderer SwiftUI puro).
  - Personagem animado (o dôde "vivo"): **Rive** (runtime nativo iOS) — importar a arte e animar idle/reações. *(recomendado pro personagem)*
- Onde ficam os SVGs hoje? (precisam vir pro repo, ex.: `art/source/` os originais e `DodeApp/Resources/Art/` os convertidos).
- Tema de moeda/economia: nome da moeda, tabela de preços, fórmula de recompensa (hoje: 1 moeda por minuto completado).

## Roadmap (MVP)

- [x] Núcleo `DodeKit`: domínio + `CompleteFocusSessionUseCase` + testes.
- [ ] Casos de uso restantes: iniciar sessão, abandonar (penalidade), comprar item, decorar casa.
- [ ] Infra SwiftData (repositórios async) + composition root.
- [ ] Instalar Xcode + gerar projeto do app (XcodeGen).
- [ ] App SwiftUI: tela Home (dôde + casa), Foco (timer + estado de bloqueio), Lojinha, Decorar.
- [ ] Bloqueio soft (scenePhase) ligado ao domínio.
- [ ] Pipeline de assets (SVG → vetor) com a arte real.
- [ ] Bloqueio ativo (Screen Time) + extensão DeviceActivity + entitlement.
