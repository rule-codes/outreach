public import Outreach

extension Outreach.Subject {
    public static let venue = Self(
        noun: "venue",
        words: .init(
            title: .init(english: "Venues", dutch: "Locaties"),
            lead: .init(english: "Every venue we would like to show in.", dutch: "Elke locatie waar we willen exposeren."),
            filters: .init(english: "Venues by status", dutch: "Locaties per status"),
            new: .init(english: "New venue", dutch: "Nieuwe locatie"),
            add: .init(english: "Add venue", dutch: "Locatie toevoegen"),
            empty: .init(english: "No venues with this status.", dutch: "Geen locaties met deze status."),
            unreadable: .init(english: "The venues cannot be read right now.", dutch: "De locaties zijn nu niet te lezen.")
        ),
        statuses: [
            .init("found", label: .init(english: "Found", dutch: "Gevonden")),
            .init("approached", label: .init(english: "Approached", dutch: "Benaderd")),
            .init("booked", label: .init(english: "Booked", dutch: "Geboekt")),
        ],
        attributes: [
            .init("site", label: .init(english: "Site", dutch: "Site")),
            .init("city", label: .init(english: "City", dutch: "Plaats")),
            .init("note", label: .init(english: "Note", dutch: "Notitie"), kind: .paragraph),
        ],
        facts: ["city"]
    )
}
