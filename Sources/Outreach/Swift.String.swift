extension Swift.String {
    init(trimmingEnds text: String) {
        var view = text[...]
        while let first = view.first, first.isWhitespace { view.removeFirst() }
        while let last = view.last, last.isWhitespace { view.removeLast() }
        self = String(view)
    }
}
