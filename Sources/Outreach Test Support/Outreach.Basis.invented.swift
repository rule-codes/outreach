public import Outreach

extension Outreach.Basis {
    public static let invented = Self(
        options: [
            .init("consent", label: .init(english: "Consent", dutch: "Toestemming")),
            .init("interest", label: .init(english: "Legitimate interest", dutch: "Gerechtvaardigd belang")),
        ],
        standard: "interest"
    )
}
