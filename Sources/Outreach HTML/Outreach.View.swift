#if HTML
    import Byte
    public import HTML
    import HTML_CSS
    import HTML_Site
    public import ISO_639
    import ISO_8601_1
    public import Outreach
    import Outreach_Words
    import Tagged

    extension Outreach {
        public struct View: Sendable {
            let subject: Outreach.Subject
            let basis: Outreach.Basis
            let language: ISO.`639`.Alpha2
            let address: String
            let words: Outreach.Words
            let listing: Outreach.Overview?
            let filter: String
            let refused: Outreach.Refusal?
            let next: String?

            public init(
                _ listing: Outreach.Overview?,
                subject: Outreach.Subject,
                basis: Outreach.Basis,
                filter: String = "",
                refused: Outreach.Refusal? = nil,
                language: ISO.`639`.Alpha2,
                address: String,
                next: String? = nil
            ) {
                self.listing = listing
                self.subject = subject
                self.basis = basis
                self.filter = filter
                self.refused = refused
                self.language = language
                self.address = address
                self.next = next
                self.words = Outreach.Words(language)
            }
        }
    }

    extension Outreach.View: HTML.View {
        public var body: some HTML.View {
            HTML.p { subject.words.lead(language) }.class(HTML.Site.Class.soft)
            chips
            if let refused {
                HTML.Site.Notice(words.refusal(refused), kind: .problem)
            }
            HTML.details {
                HTML.summary { subject.words.new(language) }.class(HTML.Site.Class.action, HTML.Site.Class.quiet)
                form(nil, details: nil)
            }
            if let listing {
                if listing.entries.isEmpty {
                    HTML.p { subject.words.empty(language) }.class(HTML.Site.Class.soft)
                } else {
                    HTML.Site.Listing { listing.entries.map(row) }
                }
                if let next {
                    HTML.p { HTML.a(href: .init(value: next)) { words.next } }
                }
                HTML.h2 { words.alone }
                if !listing.people.isEmpty {
                    HTML.Site.Listing { listing.people.map { part($0, entry: nil) } }
                }
                person(nil, details: nil, entry: nil)
            } else {
                HTML.Site.Notice(subject.words.unreadable(language), kind: .problem)
            }
        }

        var chips: HTML.Site.Chips {
            let counts = listing?.counts ?? [:]
            let all = HTML.Site.Link(words.all, to: address, count: .init(UInt(counts.values.reduce(0, +))))
            let each = subject.statuses.map { status in
                (
                    status.key,
                    HTML.Site.Link(
                        status.label(language),
                        to: address + (address.contains("?") ? "&" : "?") + "status=\(status.key)",
                        count: .init(UInt(counts[status.key] ?? 0))
                    )
                )
            }
            return HTML.Site.Chips(
                [all] + each.map(\.1),
                current: each.first { $0.0 == filter }?.1.address ?? all.address,
                label: subject.words.filters(language)
            )
        }
    }

    extension Outreach.View {
        public var bytes: [UInt8] {
            ContiguousArray<Byte>(self, configuration: nil).map(\.bitPattern)
        }
    }

    extension Outreach.View {
        func row(_ entry: Outreach.Entry) -> Row {
            let number = entry.number.underlying
            let details = entry.details
            let people =
                [HTML.Site.Select.Option(words.nobody, value: "")]
                + entry.contacts.map { HTML.Site.Select.Option($0.details.name.description, value: "\($0.number.underlying)") }
            let facts = [subject.status(details.status)?.label(language) ?? details.status] + subject.facts.map { details[$0].description }
            return Row(
                number: number,
                name: details.name.description,
                facts: facts.filter { !$0.isEmpty },
                edit: form(number, details: details),
                removal: Removal(action: "entry-remove", number: number, entry: number, filter: filter, label: words.remove, address: address),
                contacts: entry.contacts.map { part($0, entry: number) },
                approaches: entry.approaches.map { sent in
                    Part(
                        edit: approach(sent.number.underlying, entry: number, of: sent.details, people: people),
                        removal: Removal(action: "approach-remove", number: sent.number.underlying, entry: number, filter: filter, label: words.remove, address: address)
                    )
                },
                addContact: person(nil, details: nil, entry: number),
                record: approach(nil, entry: number, of: nil, people: people),
                words: words
            )
        }

        func part(_ contact: Outreach.Contact, entry: Int?) -> Part {
            let number = contact.number.underlying
            return Part(
                edit: person(number, details: contact.details, entry: entry),
                removal: Removal(action: "contact-remove", number: number, entry: entry, filter: filter, label: words.remove, address: address)
            )
        }

        func form(_ number: Int?, details: Outreach.Entry.Details?) -> Edit {
            let id = "entry-\(number.map { "\($0)" } ?? "new")"
            var fields = [HTML.Site.Input(words.name, name: "name", id: "\(id)-name", value: details?.name.description ?? "", requirement: .required)]
            for attribute in subject.attributes {
                fields.append(
                    HTML.Site.Input(
                        attribute.label(language),
                        name: attribute.key,
                        id: "\(id)-\(attribute.key)",
                        value: details?[attribute.key].description ?? "",
                        kind: attribute.kind == .line ? .text : .paragraph(limit: Outreach.Text.longest),
                        requirement: .optional
                    )
                )
            }
            return Edit(
                action: number == nil ? "entry-add" : "entry-edit",
                number: number,
                entry: number,
                filter: filter,
                fields: fields,
                choices: [
                    HTML.Site.Select(
                        words.status,
                        name: "status",
                        id: "\(id)-status",
                        options: subject.statuses.map { .init($0.label(language), value: $0.key) },
                        chosen: details?.status ?? subject.initial
                    )
                ],
                submit: number == nil ? subject.words.add(language) : words.save,
                address: address
            )
        }

        func person(_ number: Int?, details: Outreach.Contact.Details?, entry: Int?) -> Edit {
            let id = "contact-\(number.map { "\($0)" } ?? "new-\(entry.map { "\($0)" } ?? "alone")")"
            func input(
                _ name: String,
                _ label: String,
                _ value: String,
                _ kind: HTML.Site.Input.Kind = .text,
                _ requirement: HTML.Site.Input.Requirement = .optional
            ) -> HTML.Site.Input {
                HTML.Site.Input(label, name: name, id: "\(id)-\(name)", value: value, kind: kind, requirement: requirement)
            }
            return Edit(
                action: number == nil ? "contact-add" : "contact-edit",
                number: number,
                entry: entry,
                filter: filter,
                fields: [
                    input("name", words.name, details?.name.description ?? "", .text, .required),
                    input("role", words.role, details?.role.description ?? ""),
                    input("organisation", words.organisation, details?.organisation.description ?? ""),
                    input("address", words.address, details?.address.description ?? ""),
                    input("source", words.source, details?.source.description ?? ""),
                    input("purpose", words.purpose, details?.purpose.description ?? ""),
                    input("informed", words.informed, details?.informed?.extended ?? "", .day),
                    input("review", words.review, details?.review.extended ?? "", .day, .required),
                    input("note", words.note, details?.note.description ?? "", .paragraph(limit: Outreach.Text.longest)),
                ],
                choices: [
                    channels(details?.channel ?? .email, id: "\(id)-channel"),
                    HTML.Site.Select(
                        words.basis,
                        name: "basis",
                        id: "\(id)-basis",
                        options: basis.options.map { .init($0.label(language), value: $0.key) },
                        chosen: details?.basis ?? basis.standard
                    ),
                ],
                submit: number == nil ? words.addContact : words.save,
                address: address
            )
        }

        func approach(_ number: Int?, entry: Int, of details: Outreach.Approach.Details?, people: [HTML.Site.Select.Option]) -> Edit {
            let id = "approach-\(number.map { "\($0)" } ?? "new-\(entry)")"
            func input(_ name: String, _ label: String, _ value: String, _ kind: HTML.Site.Input.Kind, _ requirement: HTML.Site.Input.Requirement) -> HTML.Site.Input {
                HTML.Site.Input(label, name: name, id: "\(id)-\(name)", value: value, kind: kind, requirement: requirement)
            }
            return Edit(
                action: number == nil ? "approach-add" : "approach-edit",
                number: number,
                entry: entry,
                filter: filter,
                fields: [
                    input("day", words.day, details?.day.extended ?? "", .day, .required),
                    input("sent", words.sent, details?.sent.description ?? "", .paragraph(limit: Outreach.Text.longest), .required),
                    input("reply", words.reply, details?.reply.description ?? "", .paragraph(limit: Outreach.Text.longest), .optional),
                ],
                choices: [
                    HTML.Site.Select(words.to, name: "contact", id: "\(id)-contact", options: people, chosen: details?.contact.map { "\($0.underlying)" } ?? ""),
                    channels(details?.channel ?? .email, id: "\(id)-channel"),
                ],
                submit: number == nil ? words.record : words.save,
                address: address
            )
        }

        func channels(_ channel: Outreach.Channel, id: String) -> HTML.Site.Select {
            HTML.Site.Select(
                words.channel,
                name: "channel",
                id: id,
                options: Outreach.Channel.allCases.map { (channel: Outreach.Channel) in .init(words.channel(channel), value: channel.rawValue) },
                chosen: channel.rawValue
            )
        }
    }
#endif
