public import Outreach

extension Outreach.Register {
    public static let unavailable = Self(
        listing: { _ throws(Outreach.Absence) in throw .unreadable },
        entry: { _ throws(Outreach.Absence) in throw .unreadable },
        contact: { _ throws(Outreach.Absence) in throw .unreadable },
        approach: { _ throws(Outreach.Absence) in throw .unreadable },
        entries: Outreach.Entries(
            add: { _ throws(Outreach.Refusal) in throw .unavailable },
            edit: { _ throws(Outreach.Refusal) in throw .unavailable },
            remove: { _ throws(Outreach.Refusal) in throw .unavailable }
        ),
        contacts: Outreach.Contacts(
            add: { _ throws(Outreach.Refusal) in throw .unavailable },
            edit: { _ throws(Outreach.Refusal) in throw .unavailable },
            remove: { _ throws(Outreach.Refusal) in throw .unavailable },
            purge: { _ throws(Outreach.Refusal) in throw .unavailable }
        ),
        approaches: Outreach.Log(
            add: { _ throws(Outreach.Refusal) in throw .unavailable },
            edit: { _ throws(Outreach.Refusal) in throw .unavailable },
            remove: { _ throws(Outreach.Refusal) in throw .unavailable }
        )
    )
}
