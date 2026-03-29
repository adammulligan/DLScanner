import Foundation

struct AAMVAParser {

    enum ParseError: Error, LocalizedError {
        case notAAMVA
        case invalidHeader
        case noSubfileFound

        var errorDescription: String? {
            switch self {
            case .notAAMVA: return "This barcode does not contain driver's license data."
            case .invalidHeader: return "Could not read the barcode header."
            case .noSubfileFound: return "No driver's license data found in the barcode."
            }
        }
    }

    func parse(_ rawPayload: String) throws -> DriversLicense {
        let payload = normalizeLineEndings(rawPayload)

        guard isAAMVA(payload) else {
            throw ParseError.notAAMVA
        }

        let fields = extractFields(from: payload)

        guard !fields.isEmpty else {
            throw ParseError.noSubfileFound
        }

        return buildLicense(from: fields)
    }

    // MARK: - Normalization

    private func normalizeLineEndings(_ raw: String) -> String {
        raw.replacingOccurrences(of: "\r\n", with: "\n")
           .replacingOccurrences(of: "\r", with: "\n")
    }

    // MARK: - Validation

    private func isAAMVA(_ payload: String) -> Bool {
        let trimmed = payload.trimmingCharacters(in: .whitespacesAndNewlines)
        // Must start with @ or contain ANSI/AAMVA header
        if trimmed.hasPrefix("@") { return true }
        if trimmed.contains("ANSI ") || trimmed.contains("AAMVA") { return true }
        // Some cards omit the @ but still have DL subfile markers
        if trimmed.contains("DL") || trimmed.contains("ID") {
            // Check for AAMVA-style field patterns
            let fieldPattern = try? NSRegularExpression(pattern: "D[A-Z]{2}[^\n]+", options: [])
            let range = NSRange(trimmed.startIndex..., in: trimmed)
            let matches = fieldPattern?.numberOfMatches(in: trimmed, options: [], range: range) ?? 0
            return matches >= 3
        }
        return false
    }

    // MARK: - Field Extraction

    private func extractFields(from payload: String) -> [String: String] {
        var fields: [String: String] = [:]

        // Split on record separator and newlines to find subfile content
        let segments = payload.components(separatedBy: CharacterSet(charactersIn: "\u{1e}\n"))

        for segment in segments {
            let trimmed = segment.trimmingCharacters(in: .whitespacesAndNewlines)

            // Skip header lines
            if trimmed.hasPrefix("@") || trimmed.hasPrefix("ANSI ") || trimmed.hasPrefix("AAMVA") {
                continue
            }

            // Try to extract fields from this segment
            // Fields start with a known pattern: typically 3 uppercase chars
            extractFieldsFromLine(trimmed, into: &fields)
        }

        // Also try a full-payload regex approach for robustness
        extractFieldsWithRegex(from: payload, into: &fields)

        return fields
    }

    private func extractFieldsFromLine(_ line: String, into fields: inout [String: String]) {
        let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 3 else { return }

        // Check if this line starts with a subfile designator (DL, ID, ZS, ZC, etc.)
        let first2 = String(trimmed.prefix(2))
        var content = trimmed
        if first2 == "DL" || first2 == "ID" || (first2.hasPrefix("Z") && first2.count == 2) {
            content = String(trimmed.dropFirst(2))
        }

        // Try to parse as element ID + value
        if content.count >= 3 {
            let elementID = String(content.prefix(3))
            if elementID.allSatisfy({ $0.isUppercase || $0.isNumber }) {
                let value = String(content.dropFirst(3)).trimmingCharacters(in: .whitespaces)
                if !value.isEmpty {
                    fields[elementID] = value
                }
            }
        }
    }

    private func extractFieldsWithRegex(from payload: String, into fields: inout [String: String]) {
        // Match 3-char element IDs followed by values
        // Element IDs are uppercase letters (first char D, Z, or other) followed by 2 alphanumeric chars
        guard let regex = try? NSRegularExpression(
            pattern: "(?:^|\\n|\\r|\\u001e)(?:DL|ID)?([A-Z][A-Z0-9]{2})([^\\n\\r\\u001e]*)",
            options: []
        ) else { return }

        let nsPayload = payload as NSString
        let range = NSRange(location: 0, length: nsPayload.length)
        let matches = regex.matches(in: payload, options: [], range: range)

        for match in matches {
            guard match.numberOfRanges >= 3 else { continue }
            let idRange = match.range(at: 1)
            let valueRange = match.range(at: 2)

            guard idRange.location != NSNotFound, valueRange.location != NSNotFound else { continue }

            let elementID = nsPayload.substring(with: idRange)
            let value = nsPayload.substring(with: valueRange).trimmingCharacters(in: .whitespaces)

            // Don't overwrite already-found fields (first match wins)
            if fields[elementID] == nil && !value.isEmpty {
                fields[elementID] = value
            }
        }
    }

    // MARK: - Build License

    private func buildLicense(from fields: [String: String]) -> DriversLicense {
        let knownIDs: Set<String> = [
            "DAC", "DCT", "DCS", "DAD", "DBB", "DBA", "DBD", "DAQ",
            "DAG", "DAI", "DAJ", "DAK", "DBC", "DAY", "DAU", "DCG",
            "DCD", "DCB", "DCE", "DDC", "DAA"
        ]

        // Collect other fields
        let otherFields: [(id: String, value: String)] = fields
            .filter { !knownIDs.contains($0.key) }
            .sorted { $0.key < $1.key }
            .map { (id: $0.key, value: $0.value) }

        // Handle full name field (DAA) - some older versions use this
        var firstName = fields["DAC"] ?? fields["DCT"]
        var lastName = fields["DCS"]
        var middleName = fields["DAD"]

        if firstName == nil, lastName == nil, let fullName = fields["DAA"] {
            let parts = parseFullName(fullName)
            lastName = parts.last
            firstName = parts.first
            middleName = parts.middle
        }

        return DriversLicense(
            firstName: firstName?.trimmedOrNil,
            lastName: lastName?.trimmedOrNil,
            middleName: middleName?.trimmedOrNil,
            dateOfBirth: fields["DBB"].flatMap { AAMVAFieldDefinitions.formatDate($0) },
            expirationDate: fields["DBA"].flatMap { AAMVAFieldDefinitions.formatDate($0) },
            issueDate: fields["DBD"].flatMap { AAMVAFieldDefinitions.formatDate($0) },
            licenseNumber: fields["DAQ"]?.trimmedOrNil,
            streetAddress: fields["DAG"]?.trimmedOrNil,
            city: fields["DAI"]?.trimmedOrNil,
            state: fields["DAJ"]?.trimmedOrNil,
            postalCode: fields["DAK"]?.trimmingCharacters(in: .whitespaces).trimmedOrNil,
            sex: fields["DBC"].map { AAMVAFieldDefinitions.decodeSex($0) },
            eyeColor: fields["DAY"].map { AAMVAFieldDefinitions.decodeEyeColor($0) },
            height: fields["DAU"].map { AAMVAFieldDefinitions.decodeHeight($0) },
            country: fields["DCG"]?.trimmedOrNil,
            licenseClass: (fields["DCD"] ?? fields["DCA"])?.trimmedOrNil,
            restrictions: fields["DCB"]?.trimmedOrNil,
            endorsements: fields["DCE"]?.trimmedOrNil,
            vehicleClass: fields["DDC"]?.trimmedOrNil,
            otherFields: otherFields
        )
    }

    private func parseFullName(_ fullName: String) -> (last: String?, first: String?, middle: String?) {
        // DAA format is typically "LAST,FIRST,MIDDLE" or "LAST,FIRST MIDDLE"
        let parts = fullName.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        switch parts.count {
        case 1:
            let words = fullName.components(separatedBy: " ")
            if words.count >= 2 {
                return (last: words.last, first: words.first, middle: words.count > 2 ? words[1] : nil)
            }
            return (last: fullName, first: nil, middle: nil)
        case 2:
            return (last: parts[0], first: parts[1], middle: nil)
        default:
            return (last: parts[0], first: parts[1], middle: parts[2])
        }
    }
}

private extension String {
    var trimmedOrNil: String? {
        let t = trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? nil : t
    }
}
