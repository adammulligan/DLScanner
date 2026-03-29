import Foundation

struct DriversLicense {
    let firstName: String?
    let lastName: String?
    let middleName: String?
    let dateOfBirth: String?
    let expirationDate: String?
    let issueDate: String?
    let licenseNumber: String?
    let streetAddress: String?
    let city: String?
    let state: String?
    let postalCode: String?
    let sex: String?
    let eyeColor: String?
    let height: String?
    let country: String?
    let licenseClass: String?
    let restrictions: String?
    let endorsements: String?
    let vehicleClass: String?
    let otherFields: [(id: String, value: String)]

    var isExpired: Bool {
        guard let expString = expirationDate else { return false }
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd/yyyy"
        guard let expDate = formatter.date(from: expString) else { return false }
        return expDate < Date()
    }

    var personalInfoFields: [(label: String, value: String)] {
        var fields: [(String, String)] = []
        if let v = fullName { fields.append(("Full Name", v)) }
        if let v = dateOfBirth { fields.append(("Date of Birth", v)) }
        if let v = sex { fields.append(("Sex", v)) }
        if let v = eyeColor { fields.append(("Eye Color", v)) }
        if let v = height { fields.append(("Height", v)) }
        return fields
    }

    var licenseDetailFields: [(label: String, value: String)] {
        var fields: [(String, String)] = []
        if let v = licenseNumber { fields.append(("License Number", v)) }
        if let v = licenseClass { fields.append(("License Class", v)) }
        if let v = vehicleClass { fields.append(("Vehicle Class", v)) }
        if let v = restrictions { fields.append(("Restrictions", v)) }
        if let v = endorsements { fields.append(("Endorsements", v)) }
        if let v = issueDate { fields.append(("Issue Date", v)) }
        if let v = expirationDate {
            fields.append(("Expiration Date", v))
        }
        return fields
    }

    var addressFields: [(label: String, value: String)] {
        var fields: [(String, String)] = []
        if let v = streetAddress { fields.append(("Street Address", v)) }
        if let v = city { fields.append(("City", v)) }
        if let v = state { fields.append(("State", v)) }
        if let v = postalCode { fields.append(("ZIP Code", v)) }
        if let v = country { fields.append(("Country", v)) }
        return fields
    }

    private var fullName: String? {
        let parts = [firstName, middleName, lastName].compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: " ")
    }
}
