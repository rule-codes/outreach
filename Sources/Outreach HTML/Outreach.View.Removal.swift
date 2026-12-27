#if HTML
    import HTML
    import HTML_CSS
    import HTML_Site
    import Outreach

    extension Outreach.View {
        struct Removal {
            let action: String
            let number: Int
            let entry: Int?
            let filter: String
            let label: String
            let address: String
        }
    }

    extension Outreach.View.Removal: HTML.View {
        var body: some HTML.View {
            HTML.Site.Actions {
                HTML.Site.Form(action: String(address.prefix { $0 != "?" }), fields: hidden) {
                    HTML.button { label }
                        .class(HTML.Site.Class.action, HTML.Site.Class.quiet)
                        .attribute("type", "submit")
                }
            }
        }

        var hidden: [HTML.Site.Field] {
            var hidden = [HTML.Site.Field(name: "action", value: action), HTML.Site.Field(name: "number", value: "\(number)")]
            if let entry { hidden.append(HTML.Site.Field(name: "subject", value: "\(entry)")) }
            hidden.append(HTML.Site.Field(name: "filter", value: filter))
            return hidden
        }
    }
#endif
