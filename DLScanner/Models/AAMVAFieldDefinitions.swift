import Foundation

enum AAMVAFieldDefinitions {

    static let displayLabels: [String: String] = [
        "DAC": "First Name",
        "DCT": "First Name",
        "DCS": "Last Name",
        "DAD": "Middle Name",
        "DBB": "Date of Birth",
        "DBA": "Expiration Date",
        "DBD": "Issue Date",
        "DAQ": "License Number",
        "DAG": "Street Address",
        "DAI": "City",
        "DAJ": "State",
        "DAK": "ZIP Code",
        "DBC": "Sex",
        "DAY": "Eye Color",
        "DAU": "Height",
        "DCG": "Country",
        "DCD": "License Class",
        "DCB": "Restrictions",
        "DCE": "Endorsements",
        "DDC": "Vehicle Class",
        "DAA": "Full Name",
        "DAB": "Last Name",
        "DAE": "Name Suffix",
        "DAF": "Name Prefix",
        "DAH": "Street Address Line 2",
        "DAL": "Street Address",
        "DAM": "Street Address Line 2",
        "DAN": "City",
        "DAO": "State",
        "DAP": "ZIP Code",
        "DAR": "License Class",
        "DAS": "Restrictions",
        "DAT": "Endorsements",
        "DAW": "Weight (lbs)",
        "DAX": "Weight (kg)",
        "DAZ": "Hair Color",
        "DBA": "Expiration Date",
        "DBB": "Date of Birth",
        "DBC": "Sex",
        "DBD": "Issue Date",
        "DBI": "Place of Birth",
        "DBJ": "Audit Information",
        "DBK": "Inventory Control",
        "DCA": "License Class",
        "DCB": "Restrictions",
        "DCD": "License Class",
        "DCE": "Endorsements",
        "DCF": "Document Discriminator",
        "DCG": "Country",
        "DCH": "Federal Commercial Vehicle Codes",
        "DCI": "Place of Birth",
        "DCJ": "Audit Information",
        "DCK": "Inventory Control",
        "DCL": "Race/Ethnicity",
        "DCM": "Standard Vehicle Class",
        "DCN": "Standard Endorsements",
        "DCO": "Standard Restrictions",
        "DCP": "Vehicle Class Description",
        "DCQ": "Endorsement Description",
        "DCR": "Restriction Description",
        "DCS": "Last Name",
        "DCT": "First Name",
        "DCU": "Name Suffix",
        "DDA": "Compliance Type",
        "DDB": "Card Revision Date",
        "DDC": "Vehicle Class",
        "DDD": "DL Endorsement Code Description",
        "DDE": "Family Name Truncation",
        "DDF": "First Name Truncation",
        "DDG": "Middle Name Truncation",
        "DDH": "Under 18 Until",
        "DDI": "Under 19 Until",
        "DDJ": "Under 21 Until",
        "DDK": "Organ Donor",
        "DDL": "Veteran Indicator",
    ]

    static let knownFieldIDs: Set<String> = Set(displayLabels.keys)

    // MARK: - Sex decoding

    static func decodeSex(_ value: String) -> String {
        switch value.trimmingCharacters(in: .whitespaces) {
        case "1": return "Male"
        case "2": return "Female"
        case "9": return "Not Specified"
        default: return value
        }
    }

    // MARK: - Eye color decoding

    static let eyeColorMap: [String: String] = [
        "BLK": "Black",
        "BLU": "Blue",
        "BRO": "Brown",
        "BRN": "Brown",
        "GRY": "Gray",
        "GRN": "Green",
        "HAZ": "Hazel",
        "MAR": "Maroon",
        "PNK": "Pink",
        "DIC": "Dichromatic",
        "UNK": "Unknown",
    ]

    static func decodeEyeColor(_ code: String) -> String {
        let trimmed = code.trimmingCharacters(in: .whitespaces).uppercased()
        return eyeColorMap[trimmed] ?? trimmed
    }

    // MARK: - Height decoding

    static func decodeHeight(_ value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespaces)

        // Format: "NNN" where first digit is feet, rest is inches (e.g., "510" = 5'10")
        // Some states use "FT IN" or just digits
        if trimmed.hasSuffix("cm") || trimmed.hasSuffix("CM") {
            return trimmed
        }

        if trimmed.hasSuffix("in") || trimmed.hasSuffix("IN") {
            let digits = trimmed.dropLast(2).trimmingCharacters(in: .whitespaces)
            if let totalInches = Int(digits) {
                let feet = totalInches / 12
                let inches = totalInches % 12
                return "\(feet)'\(inches)\""
            }
            return trimmed
        }

        // Pure digits: could be FII (feet + inches as 3 digits) or total inches
        if let _ = Int(trimmed) {
            if trimmed.count == 3 {
                let feet = String(trimmed.prefix(1))
                let inches = String(trimmed.suffix(2))
                if let f = Int(feet), let i = Int(inches), f >= 3, f <= 7, i >= 0, i <= 11 {
                    return "\(f)'\(i)\""
                }
            }
            // Try as total inches
            if let totalInches = Int(trimmed), totalInches >= 48, totalInches <= 96 {
                let feet = totalInches / 12
                let inches = totalInches % 12
                return "\(feet)'\(inches)\""
            }
        }

        return trimmed
    }

    // MARK: - Date formatting

    static func formatDate(_ value: String) -> String? {
        let trimmed = value.trimmingCharacters(in: .whitespaces)
        guard trimmed.count == 8, trimmed.allSatisfy(\.isNumber) else { return nil }

        let mm = String(trimmed.prefix(2))
        let dd = String(trimmed.dropFirst(2).prefix(2))
        let yyyy = String(trimmed.suffix(4))

        guard let month = Int(mm), let day = Int(dd), let year = Int(yyyy),
              month >= 1, month <= 12, day >= 1, day <= 31, year >= 1900, year <= 2100 else {
            return nil
        }

        return "\(mm)/\(dd)/\(yyyy)"
    }
}
