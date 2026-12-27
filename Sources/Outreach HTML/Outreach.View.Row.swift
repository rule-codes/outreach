#if HTML
    import HTML
    import HTML_CSS
    import HTML_Site
    import Outreach
    import Outreach_Words

    extension Outreach.View {
        struct Row {
            let number: Int
            let name: String
            let facts: [String]
            let edit: Edit
            let removal: Removal
            let contacts: [Part]
            let approaches: [Part]
            let addContact: Edit
            let record: Edit
            let words: Outreach.Words
        }
    }

    extension Outreach.View.Row: HTML.View {
        var body: some HTML.View {
            HTML.Site.Row(name, facts: facts, id: "entry-\(number)", opening: .folded(group: "outreach-entries")) {
                edit
                removal
                HTML.h2 { words.contacts }
                if contacts.isEmpty {
                    HTML.p { words.empty.contacts }.class(HTML.Site.Class.soft)
                } else {
                    HTML.Site.Listing { contacts }
                }
                addContact
                HTML.h2 { words.approaches }
                if approaches.isEmpty {
                    HTML.p { words.empty.approaches }.class(HTML.Site.Class.soft)
                } else {
                    HTML.Site.Listing { approaches }
                }
                record
            }
        }
    }
#endif
