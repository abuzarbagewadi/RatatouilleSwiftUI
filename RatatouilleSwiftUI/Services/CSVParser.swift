import Foundation

enum CSVParser {
    static func parse(_ input: String) -> [[String]] {
        var rows: [[String]] = []
        var row: [String] = []
        var field = ""
        var isInsideQuotes = false
        var index = input.startIndex

        while index < input.endIndex {
            let character = input[index]
            let nextIndex = input.index(after: index)
            let nextCharacter = nextIndex < input.endIndex ? input[nextIndex] : nil

            if character == "\"" {
                if isInsideQuotes, nextCharacter == "\"" {
                    field.append("\"")
                    index = nextIndex
                } else {
                    isInsideQuotes.toggle()
                }
            } else if character == ",", !isInsideQuotes {
                row.append(field)
                field = ""
            } else if (character == "\n" || character == "\r"), !isInsideQuotes {
                if character == "\r", nextCharacter == "\n" {
                    index = nextIndex
                }
                row.append(field)
                rows.append(row)
                row = []
                field = ""
            } else {
                field.append(character)
            }

            index = input.index(after: index)
        }

        if !field.isEmpty || !row.isEmpty {
            row.append(field)
            rows.append(row)
        }

        return rows
    }
}
