import Foundation

// Catálogo tipado de todos os assets do DôDe (nomes batem com o Asset Catalog,
// que por sua vez batem com os nomes do Figma: d01–d07, da0–da7, etc.).
// Labels de pose são inferidos pela posição no Figma — ajustar quando confirmado.
enum DodeArt {
    struct Asset: Identifiable {
        let name: String   // nome no Asset Catalog
        let label: String  // rótulo amigável
        var id: String { name }
    }

    // Personagem masculino — d01..d07 + cabeças
    static let dode: [Asset] = [
        .init(name: "d01", label: "parado"),
        .init(name: "d02", label: "acenando"),
        .init(name: "d04", label: "andando"),
        .init(name: "d03", label: "correndo"),
        .init(name: "d05", label: "cansado"),
        .init(name: "d06", label: "sentado"),
        .init(name: "d07", label: "sentado frente"),
        .init(name: "dode-head", label: "cabeça"),
        .init(name: "dode-head-alt", label: "cabeça 2"),
    ]

    // Personagem feminino — da0 (cabeça) + da1..da7
    static let doda: [Asset] = [
        .init(name: "da0", label: "cabeça"),
        .init(name: "da1", label: "parada"),
        .init(name: "da2", label: "acenando"),
        .init(name: "da3", label: "andando"),
        .init(name: "da4", label: "parada 2"),
        .init(name: "da5", label: "sentada"),
        .init(name: "da6", label: "na cadeira"),
        .init(name: "da7", label: "pernas cruzadas"),
    ]

    // Frames de animação (levantar/sentar) — naming a refinar com o uso
    static let animation: [Asset] = [
        .init(name: "do-levantando", label: "levantar (hero)"),
        .init(name: "doda-levantando-1", label: "levantar 1"),
        .init(name: "doda-levantando-2", label: "levantar 2"),
        .init(name: "doda-levantando-1b", label: "levantar 1b"),
        .init(name: "doda-levantando-final", label: "levantar final"),
        .init(name: "dode-sentando-1", label: "sentar 1"),
    ]

    // Itens compráveis da loja
    static let items: [Asset] = [
        .init(name: "luminaria-2", label: "luminária"),
        .init(name: "luminaria", label: "luminária mesa"),
        .init(name: "computador", label: "computador"),
        .init(name: "tv", label: "tv"),
        .init(name: "sofa", label: "sofá"),
        .init(name: "estante", label: "estante"),
        .init(name: "cadeira", label: "cadeira"),
        .init(name: "cachorro", label: "cachorro"),
        .init(name: "gato", label: "gato"),
        .init(name: "arvore", label: "árvore"),
        .init(name: "vaso-de-planta", label: "vaso"),
        .init(name: "carro", label: "carro"),
    ]

    // Marca
    static let logoFull = "logo-full"

    // Atalhos semânticos usados na UI
    static let idle = "d01"
    static let crossLegged = "da7"
    static let head = "dode-head"
}
