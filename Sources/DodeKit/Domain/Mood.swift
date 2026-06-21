/// Humor do dôde — reflete como o usuário tem tratado as sessões de foco.
public enum Mood: String, Sendable, CaseIterable {
    case happy      // acabou de completar uma sessão
    case content    // estado neutro/padrão
    case sad        // sessão abandonada
    case sleeping   // ocioso / sem sessão há um tempo
}
