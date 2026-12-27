#if HTML
    public import Form
    public import Outreach
    import Tagged

    extension Outreach.Site {
        public static let actions: Set<String> = [
            "entry-add", "entry-edit", "entry-remove",
            "contact-add", "contact-edit", "contact-remove",
            "approach-add", "approach-edit", "approach-remove",
        ]

        public func post(_ form: [Form.Pair]) async -> Answer? {
            let values = Self.values(form)
            let action = values["action"] ?? ""
            guard Self.actions.contains(action) else { return nil }
            let filter = values["filter"].flatMap(subject.status).map { "status=\($0.key)" }
            let back = address + (filter.map { (address.contains("?") ? "&" : "?") + $0 } ?? "")
            let joiner = back.contains("?") ? "&" : "?"
            var entry = values["subject"].flatMap { Int($0) }
            let anchor = { entry.map { "#entry-\($0)" } ?? "" }
            do throws(Outreach.Refusal) {
                if action == "entry-add" {
                    entry = try await register.entries.add(try Outreach.Entry.Details(values: values, subject: subject)).underlying
                    return .redirect(back + anchor())
                }
                if action == "contact-add" {
                    _ = try await register.contacts.add(try Outreach.Contact.Details(values: values, basis: basis), to: entry.map { .init($0) })
                    return .redirect(back + anchor())
                }
                if action == "approach-add" {
                    guard let entry else { return .redirect(back) }
                    _ = try await register.approaches.add(try Outreach.Approach.Details(values: values), for: .init(entry))
                    return .redirect(back + anchor())
                }
                guard let number = values["number"].flatMap({ Int($0) }) else { return .redirect(back) }
                switch action {
                case "entry-edit": try await register.entries.edit(.init(number), details: try Outreach.Entry.Details(values: values, subject: subject))

                case "entry-remove":
                    try await register.entries.remove(.init(number))
                    entry = nil

                case "contact-edit": try await register.contacts.edit(.init(number), details: try Outreach.Contact.Details(values: values, basis: basis))
                case "contact-remove": try await register.contacts.remove(.init(number))
                case "approach-edit": try await register.approaches.edit(.init(number), details: try Outreach.Approach.Details(values: values))
                default: try await register.approaches.remove(.init(number))
                }
            } catch .unavailable {
                return .unavailable
            } catch {
                let refusal: Outreach.Refusal = error
                return .redirect(back + joiner + "refused=\(refusal.rawValue)" + anchor())
            }
            return .redirect(back + anchor())
        }
    }
#endif
