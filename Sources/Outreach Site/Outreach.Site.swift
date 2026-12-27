#if HTML
    public import Form
    public import ISO_639
    public import ISO_8601_1
    public import Outreach
    import Outreach_HTML
    import Tagged

    extension Outreach {
        public struct Site: Sendable {
            let register: Outreach.Register
            let subject: Outreach.Subject
            let basis: Outreach.Basis
            let address: String
            let language: ISO.`639`.Alpha2
            let today: @Sendable () -> ISO.`8601`.`1`.CalendarDate?

            public init(
                _ register: Outreach.Register,
                subject: Outreach.Subject,
                basis: Outreach.Basis,
                address: String,
                language: ISO.`639`.Alpha2,
                today: @escaping @Sendable () -> ISO.`8601`.`1`.CalendarDate?
            ) {
                self.register = register
                self.subject = subject
                self.basis = basis
                self.address = address
                self.language = language
                self.today = today
            }
        }
    }

    extension Outreach.Site {
        public static let length = 50

        public func name() -> String {
            subject.words.title(language)
        }

        public func page(_ query: [Form.Pair]) async -> Answer {
            let values = Self.values(query)
            if let day = today() {
                do throws(Outreach.Refusal) { _ = try await register.contacts.purge(before: day) } catch {}
            }
            let filter = values["status"].flatMap(subject.status)?.key
            var listing: Outreach.Overview?
            do throws(Outreach.Absence) { listing = try await register.listing(filter, after: values["after"], limit: Self.length) } catch {}
            var next: String?
            if let after = listing?.next, let text = Self.text(["after": after, "status": filter]) {
                next = address + (address.contains("?") ? "&" : "?") + text
            }
            let view = Outreach.View(
                listing,
                subject: subject,
                basis: basis,
                filter: filter ?? "",
                refused: values["refused"].flatMap(Outreach.Refusal.init(rawValue:)),
                language: language,
                address: address,
                next: next
            )
            return .page(view.bytes)
        }

        static func values(_ pairs: [Form.Pair]) -> [String: String] {
            var values: [String: String] = [:]
            for pair in pairs {
                values[pair.name] = pair.value
            }
            return values
        }

        static func text(_ values: [String: String?]) -> String? {
            do throws(Form.Error) {
                return try Form.Dictionary(String.fields).text(values.compactMapValues { $0 })
            } catch {
                return nil
            }
        }
    }
#endif
