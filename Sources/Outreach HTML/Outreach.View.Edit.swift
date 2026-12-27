#if HTML
    import HTML
    import HTML_CSS
    import HTML_Site
    import Outreach

    extension Outreach.View {
        struct Edit {
            let action: String
            let number: Int?
            let entry: Int?
            let filter: String
            let fields: [HTML.Site.Input]
            let choices: [HTML.Site.Select]
            let submit: String
            let address: String
        }
    }

    extension Outreach.View.Edit: HTML.View {
        var body: some HTML.View {
            HTML.Site.Form(action: String(address.prefix { $0 != "?" }), fields: hidden) {
                choices
                fields
                HTML.button { submit }
                    .class(HTML.Site.Class.action)
                    .attribute("type", "submit")
            }
        }

        var hidden: [HTML.Site.Field] {
            var hidden = [HTML.Site.Field(name: "action", value: action)]
            if let number { hidden.append(HTML.Site.Field(name: "number", value: "\(number)")) }
            if let entry { hidden.append(HTML.Site.Field(name: "subject", value: "\(entry)")) }
            hidden.append(HTML.Site.Field(name: "filter", value: filter))
            return hidden
        }
    }
#endif
