#if MCP
    public import ISO_8601_1
    import JSON
    public import Model_Context_Protocol_Server
    public import Outreach
    import Tagged

    extension Outreach {
        public struct Tools: Sendable {
            let register: Outreach.Register
            let subject: Outreach.Subject
            let basis: Outreach.Basis
            let listing: String
            let today: @Sendable () -> ISO.`8601`.`1`.CalendarDate?

            public init(
                _ register: Outreach.Register,
                subject: Outreach.Subject,
                basis: Outreach.Basis,
                listing: String = "register",
                today: @escaping @Sendable () -> ISO.`8601`.`1`.CalendarDate?
            ) {
                self.register = register
                self.subject = subject
                self.basis = basis
                self.listing = listing
                self.today = today
            }
        }
    }

    extension Outreach.Tools {
        public static let length = 50

        public var tools: [ModelContextProtocol.Server.Tool] {
            [read, saveEntry, removeEntry, saveContact, removeContact, saveApproach, removeApproach]
        }

        public var instructions: Swift.String {
            """
            You also keep the register of those approached: each \(subject.noun), the people there and what was sent to them. \
            Read \(listing) first and use its numbers; save_\(subject.noun), save_contact and save_outreach add when no number is given \
            and otherwise change only the fields given. Every person records where we got them, the lawful basis, the purpose, when \
            they were informed and a review-by date, after which they are deleted. People's details live here only: never put them in \
            an issue, a commit or a file.
            """
        }
    }

    extension Outreach.Tools {
        var saveApproach: ModelContextProtocol.Server.Tool {
            let parameters = [number(), number(subject.noun), number("contact"), text("sent"), day("day"), channel, text("reply")]
            return tool(
                "save_outreach",
                "Record what was sent to a \(subject.noun) (give \(subject.noun)), or change a record by its number: fields given replace those fields, others stay. Returns the \(subject.noun).",
                parameters
            ) { arguments in
                await answer { () throws(Outreach.Refusal) in
                    let target: Outreach.Entry.Number
                    if let id = arguments["number"].flatMap({ Int($0) }) {
                        let current = try await approach(.init(id))
                        let values = current.details.fields.merging(arguments) { _, given in given }
                        try await register.approaches.edit(.init(id), details: try Outreach.Approach.Details(values: values))
                        target = current.entry
                    } else {
                        guard let number = arguments[subject.noun].flatMap({ Int($0) }) else { throw .notFound }
                        target = .init(number)
                        _ = try await register.approaches.add(try Outreach.Approach.Details(values: arguments), for: target)
                    }
                    return json(try await entry(target))
                }
            }
        }

        var removeApproach: ModelContextProtocol.Server.Tool {
            removal("outreach", "Remove an outreach record by its number.") { id throws(Outreach.Refusal) in
                try await register.approaches.remove(.init(id))
            }
        }

        func approach(_ number: Outreach.Approach.Number) async throws(Outreach.Refusal) -> Outreach.Approach {
            do throws(Outreach.Absence) {
                return try await register.approach(number)
            } catch {
                throw error == .notFound ? .notFound : .unavailable
            }
        }
    }

    extension Outreach.Tools {
        var saveContact: ModelContextProtocol.Server.Tool {
            let parameters: [ModelContextProtocol.Server.Parameter] =
                [number(), number(subject.noun), text("name"), text("role"), text("organisation"), channel, text("address"), text("note"), text("source")]
                + [.init(name: "basis", schema: .choice(basis.options.map(\.key)), isRequired: false), text("purpose"), day("informed"), day("review")]
            return tool(
                "save_contact",
                "Add a person, to a \(subject.noun) when \(subject.noun) is given and on their own otherwise, or change a contact by its number: fields given replace those fields, others stay. A new person needs review (the day after which they are deleted), and records where we got them (source), the lawful basis and the purpose. Returns the \(subject.noun), or the person when they are on their own.",
                parameters
            ) { arguments in
                await answer { () throws(Outreach.Refusal) in
                    let saved: Outreach.Contact.Number
                    if let id = arguments["number"].flatMap({ Int($0) }) {
                        saved = .init(id)
                        let current = try await contact(saved)
                        let values = current.details.fields.merging(arguments) { _, given in given }
                        try await register.contacts.edit(saved, details: try Outreach.Contact.Details(values: values, basis: basis))
                    } else {
                        let details = try Outreach.Contact.Details(values: arguments, basis: basis)
                        saved = try await register.contacts.add(details, to: arguments[subject.noun].flatMap { Int($0) }.map { .init($0) })
                    }
                    let person = try await contact(saved)
                    guard let number = person.entry else { return json(person) }
                    return json(try await entry(number))
                }
            }
        }

        var removeContact: ModelContextProtocol.Server.Tool {
            removal("contact", "Remove a contact by its number.") { id throws(Outreach.Refusal) in
                try await register.contacts.remove(.init(id))
            }
        }

        func contact(_ number: Outreach.Contact.Number) async throws(Outreach.Refusal) -> Outreach.Contact {
            do throws(Outreach.Absence) {
                return try await register.contact(number)
            } catch {
                throw error == .notFound ? .notFound : .unavailable
            }
        }
    }

    extension Outreach.Tools {
        func number(_ name: Swift.String = "number") -> ModelContextProtocol.Server.Parameter {
            .init(name: name, schema: .integer, isRequired: false)
        }

        func text(_ name: Swift.String) -> ModelContextProtocol.Server.Parameter {
            .init(name: name, schema: .string, isRequired: false)
        }

        func day(_ name: Swift.String) -> ModelContextProtocol.Server.Parameter {
            .init(name: name, schema: .string, description: "YYYY-MM-DD", isRequired: false)
        }

        var channel: ModelContextProtocol.Server.Parameter {
            .init(name: "channel", schema: .choice(of: Outreach.Channel.self), isRequired: false)
        }

        func tool(
            _ name: Swift.String,
            _ description: Swift.String,
            _ parameters: [ModelContextProtocol.Server.Parameter],
            environment: ModelContextProtocol.Server.Tool.Environment = .modified,
            call: @escaping @Sendable ([Swift.String: Swift.String]) async -> ModelContextProtocol.Tool.Call.Result
        ) -> ModelContextProtocol.Server.Tool {
            ModelContextProtocol.Server.Tool(name: name, description: description, parameters: parameters, annotations: environment.annotations) { arguments in
                do throws(ModelContextProtocol.Server.Parameter.Mismatch) {
                    return await call(try parameters.texts(of: arguments))
                } catch {
                    return Self.failure("\(error.name) does not fit: see the tool's parameters")
                }
            }
        }

        func removal(
            _ noun: Swift.String,
            _ description: Swift.String,
            remove: @escaping @Sendable (Int) async throws(Outreach.Refusal) -> Void
        ) -> ModelContextProtocol.Server.Tool {
            let parameters: [ModelContextProtocol.Server.Parameter] = [.init(name: "number", schema: .integer)]
            return tool("remove_\(noun)", description, parameters) { arguments in
                await answer { () throws(Outreach.Refusal) in
                    guard let id = arguments["number"].flatMap({ Int($0) }) else { throw .notFound }
                    try await remove(id)
                    return .object([("removed", .bool(true))])
                }
            }
        }

        func answer(_ work: () async throws(Outreach.Refusal) -> JSON) async -> ModelContextProtocol.Tool.Call.Result {
            do throws(Outreach.Refusal) {
                return Self.result(try await work())
            } catch {
                return Self.failure(Self.describe(error, subject: subject, basis: basis))
            }
        }

        static func describe(_ refusal: Outreach.Refusal, subject: Outreach.Subject, basis: Outreach.Basis) -> Swift.String {
            switch refusal {
            case .notFound: "no such number; read the register for the numbers, and give \(subject.noun) when adding outreach"
            case .unnamed: "a name (or, for outreach, what was sent) is required"
            case .taken: "a \(subject.noun) with that name is already in the register"
            case .tooLong: "too long: a name is at most \(Outreach.Entry.Details.longest) characters, other text \(Outreach.Text.longest)"
            case .undated: "day is required, as YYYY-MM-DD"
            case .unreviewed: "review is required for a person, as YYYY-MM-DD: the day after which they are deleted"
            case .unreadable: "informed must be YYYY-MM-DD and basis one of \(basis.options.map(\.key).joined(separator: ", "))"
            case .unavailable: "unavailable, try again"
            }
        }

        static func failure(_ text: Swift.String) -> ModelContextProtocol.Tool.Call.Result {
            ModelContextProtocol.Tool.Call.Result(value: .object([("error", .string(text))]), outcome: .failed, layout: .indented)
        }

        static func result(_ value: JSON) -> ModelContextProtocol.Tool.Call.Result {
            ModelContextProtocol.Tool.Call.Result(value: value, layout: .indented)
        }
    }

    extension Outreach.Tools {
        var saveEntry: ModelContextProtocol.Server.Tool {
            var parameters = [number(), text("name")]
            parameters += subject.attributes.map { text($0.key) }
            parameters.append(.init(name: "status", schema: .choice(subject.statuses.map(\.key)), isRequired: false))
            return tool(
                "save_\(subject.noun)",
                "Add a \(subject.noun), or change one by its number: fields given replace those fields, others stay. Returns it.",
                parameters
            ) { arguments in
                await answer { () throws(Outreach.Refusal) in
                    let saved: Outreach.Entry.Number
                    if let id = arguments["number"].flatMap({ Int($0) }) {
                        saved = .init(id)
                        let current = try await entry(saved)
                        let values = current.details.fields.merging(arguments) { _, given in given }
                        try await register.entries.edit(saved, details: try Outreach.Entry.Details(values: values, subject: subject))
                    } else {
                        saved = try await register.entries.add(try Outreach.Entry.Details(values: arguments, subject: subject))
                    }
                    return json(try await entry(saved))
                }
            }
        }

        var removeEntry: ModelContextProtocol.Server.Tool {
            removal(subject.noun, "Remove a \(subject.noun) by its number, with its contacts and outreach.") { id throws(Outreach.Refusal) in
                try await register.entries.remove(.init(id))
            }
        }

        func entry(_ number: Outreach.Entry.Number) async throws(Outreach.Refusal) -> Outreach.Entry {
            do throws(Outreach.Absence) {
                return try await register.entry(number)
            } catch {
                throw error == .notFound ? .notFound : .unavailable
            }
        }
    }

    extension Outreach.Tools {
        func json(_ contact: Outreach.Contact) -> JSON {
            var members: [(Swift.String, JSON)] = [
                ("number", .number(contact.number.underlying)),
                (subject.noun, contact.entry.map { .number($0.underlying) } ?? .null),
            ]
            members += contact.details.fields.sorted { $0.key < $1.key }.map { ($0.key, .string($0.value)) }
            return .object(members)
        }

        func json(_ approach: Outreach.Approach) -> JSON {
            var members: [(Swift.String, JSON)] = [
                ("number", .number(approach.number.underlying)),
                ("contact", approach.details.contact.map { .number($0.underlying) } ?? .null),
            ]
            members += approach.details.fields.filter { $0.key != "contact" }.sorted { $0.key < $1.key }.map { ($0.key, .string($0.value)) }
            return .object(members)
        }

        func json(_ entry: Outreach.Entry) -> JSON {
            var members: [(Swift.String, JSON)] = [("number", .number(entry.number.underlying)), ("name", .string(entry.details.name.description))]
            members += subject.attributes.map { ($0.key, .string(entry.details[$0.key].description)) }
            members += [
                ("status", .string(entry.details.status)),
                ("contacts", .array(entry.contacts.map(json))),
                ("outreach", .array(entry.approaches.map(json))),
            ]
            return .object(members)
        }

        func json(_ overview: Outreach.Overview) -> JSON {
            .object([
                ("counts", .object(subject.statuses.map { ($0.key, .number(overview.counts[$0.key] ?? 0)) })),
                ("entries", .array(overview.entries.map(json))),
                ("people", .array(overview.people.map(json))),
                ("next", overview.next.map(JSON.string) ?? .null),
                ("more_people", .bool(overview.morePeople)),
            ])
        }
    }

    extension Outreach.Tools {
        var read: ModelContextProtocol.Server.Tool {
            let parameters: [ModelContextProtocol.Server.Parameter] = [
                .init(name: "status", schema: .choice(subject.statuses.map(\.key)), isRequired: false),
                .init(name: "after", schema: .string, description: "The next of the last answer, for the page after it", isRequired: false),
            ]
            return tool(
                listing,
                "Each \(subject.noun) with its contacts and outreach, by name, at most \(Self.length) a call, the count per status, and the people on their own; with status, only those of that status. People past their review-by date are deleted first.",
                parameters
            ) { arguments in
                if let day = today() { do throws(Outreach.Refusal) { _ = try await register.contacts.purge(before: day) } catch {} }
                do throws(Outreach.Absence) {
                    return Self.result(json(try await register.listing(arguments["status"], after: arguments["after"], limit: Self.length)))
                } catch {
                    return Self.failure(Self.describe(Outreach.Refusal.unavailable, subject: subject, basis: basis))
                }
            }
        }
    }
#endif
