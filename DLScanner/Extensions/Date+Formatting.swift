import Foundation

extension DateFormatter {
    static let aamvaInput: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMddyyyy"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter
    }()

    static let displayOutput: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd/yyyy"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter
    }()
}

extension String {
    var aamvaDateToDisplay: String? {
        guard let date = DateFormatter.aamvaInput.date(from: self) else { return nil }
        return DateFormatter.displayOutput.string(from: date)
    }
}
