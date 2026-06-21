import SwiftUI

// Tela de preview / galeria: mostra TODOS os SVGs renderizados na paleta do DôDe,
// com troca de tema claro/escuro e amostras de fonte.
struct PreviewScreen: View {
    @State private var dark = ProcessInfo.processInfo.environment["DODE_LIGHT"] == nil

    private var ink: Color { DodePalette.ink(dark: dark) }
    private var paper: Color { DodePalette.paper(dark: dark) }

    private let cols = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)
    private let totalAssets = DodeArt.dode.count + DodeArt.doda.count
        + DodeArt.animation.count + DodeArt.items.count + 1

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                topBar
                title
                focusCard
                gallery("personagem — dôde", DodeArt.dode)
                gallery("personagem — doda", DodeArt.doda)
                gallery("animação (levantar / sentar)", DodeArt.animation)
                gallery("itens da loja", DodeArt.items)
                specimen
            }
            .padding(20)
            .frame(maxWidth: .infinity)
        }
        .background(paper.ignoresSafeArea())
        .animation(.easeInOut(duration: 0.25), value: dark)
    }

    private var topBar: some View {
        HStack {
            Button { dark.toggle() } label: {
                Image(systemName: dark ? "sun.max" : "moon.stars")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(ink)
                    .frame(width: 40, height: 40)
                    .overlay(Circle().stroke(ink.opacity(0.5), lineWidth: 1.5))
            }
            Spacer()
            HStack(spacing: 6) {
                coin
                Text("1.240").font(.fredoka(17, bold: true)).foregroundStyle(ink)
            }
            .padding(.horizontal, 14).padding(.vertical, 8)
            .overlay(Capsule().stroke(ink.opacity(0.5), lineWidth: 1.5))
        }
    }

    private var title: some View {
        VStack(spacing: 2) {
            Text("DôDe").font(.shantell(52, bold: true)).foregroundStyle(ink)
            Text("todos os \(totalAssets) desenhos, renderizados")
                .font(.cozy(13)).foregroundStyle(ink.opacity(0.7))
        }
    }

    private var focusCard: some View {
        VStack(spacing: 12) {
            Image(DodeArt.idle).renderingMode(.template).resizable().scaledToFit()
                .foregroundStyle(ink).frame(height: 120)
            Text("25:00").font(.fredoka(46, bold: true)).foregroundStyle(ink)
            Text("Focar 25 min")
                .font(.cozy(15, weight: .semibold)).foregroundStyle(paper)
                .padding(.horizontal, 24).padding(.vertical, 10)
                .background(Capsule().fill(ink))
        }
        .frame(maxWidth: .infinity).padding(.vertical, 20)
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(ink, lineWidth: 2))
    }

    private func gallery(_ title: String, _ assets: [DodeArt.Asset]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.cozy(17, weight: .semibold)).foregroundStyle(ink)
            LazyVGrid(columns: cols, spacing: 10) {
                ForEach(assets) { tile($0) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func tile(_ a: DodeArt.Asset) -> some View {
        VStack(spacing: 6) {
            Image(a.name).renderingMode(.template).resizable().scaledToFit()
                .foregroundStyle(ink).frame(height: 66)
            Text(a.label).font(.cozy(11)).foregroundStyle(ink.opacity(0.8)).lineLimit(1)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 12).padding(.horizontal, 4)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(ink.opacity(0.35), lineWidth: 1.2))
    }

    private var specimen: some View {
        VStack(alignment: .leading, spacing: 14) {
            Rectangle().fill(ink.opacity(0.25)).frame(height: 1).padding(.vertical, 4)
            row("Shantell Sans · títulos", Text("DôDe — bora focar").font(.shantell(22)))
            row("SF Rounded · corpo", Text("complete o foco e ganhe moedas").font(.cozy(16)))
            row("Fredoka · números", Text("25:00   ·   1.240").font(.fredoka(22, bold: true)))
            row("marca (logo-full)", AnyView(
                Image(DodeArt.logoFull).renderingMode(.template).resizable().scaledToFit()
                    .foregroundStyle(ink).frame(height: 80)
            ))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func row(_ label: String, _ content: some View) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.cozy(11)).foregroundStyle(ink.opacity(0.6))
            content.foregroundStyle(ink)
        }
    }

    private var coin: some View {
        ZStack {
            Circle().stroke(ink, lineWidth: 1.8).frame(width: 16, height: 16)
            Circle().fill(ink.opacity(0.18)).frame(width: 16, height: 16)
        }
    }
}

#Preview {
    PreviewScreen()
}
