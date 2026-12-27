#if HTML
    import HTML
    import HTML_CSS
    import HTML_Site
    import Outreach

    extension Outreach.View {
        struct Part {
            let edit: Edit
            let removal: Removal
        }
    }

    extension Outreach.View.Part: HTML.View {
        var body: some HTML.View {
            HTML.li {
                edit
                removal
            }
            .class(HTML.Site.Class.item)
        }
    }
#endif
