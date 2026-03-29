import XCTest
@testable import DLScanner

final class AAMVAParserTests: XCTestCase {

    let parser = AAMVAParser()

    // MARK: - AAMVA Version 8+ (modern format, most common)

    func testModernPayload_California() throws {
        let payload = """
        @\n\n\u{1e}\rANSI 636014080002DL00410477ZC05190089DLDCT\nDCSSMITH\nDACJOHN\nDADA\nDBB01151990\nDBA01152027\nDBD06102022\nDAQ12345678\nDAG123 MAIN ST\nDAISACRAMENTO\nDAJCA\nDAK958140000\nDBC1\nDAYBLU\nDAU510\nDCGUSA\nDCDC\nDCBNONE\nDCENONE\nDDCNONE\nDCFABC123DEF456\nDDEN\nDDFN\nDDGN\n
        """
        let license = try parser.parse(payload)

        XCTAssertEqual(license.firstName, "JOHN")
        XCTAssertEqual(license.lastName, "SMITH")
        XCTAssertEqual(license.middleName, "A")
        XCTAssertEqual(license.dateOfBirth, "01/15/1990")
        XCTAssertEqual(license.expirationDate, "01/15/2027")
        XCTAssertEqual(license.issueDate, "06/10/2022")
        XCTAssertEqual(license.licenseNumber, "12345678")
        XCTAssertEqual(license.streetAddress, "123 MAIN ST")
        XCTAssertEqual(license.city, "SACRAMENTO")
        XCTAssertEqual(license.state, "CA")
        XCTAssertEqual(license.sex, "Male")
        XCTAssertEqual(license.eyeColor, "Blue")
        XCTAssertEqual(license.height, "5'10\"")
        XCTAssertEqual(license.country, "USA")
    }

    func testModernPayload_NewYork() throws {
        let payload = """
        @\n\n\u{1e}\rANSI 636001080002DL00410477ZN05190089DLDCS\nDCSJONES\nDACMARIA\nDADLEE\nDBB03221985\nDBA03222026\nDBD11052021\nDAQA12345678901234\nDAG456 BROADWAY\nDAINEW YORK\nDAJNY\nDAK100010000\nDBC2\nDAYBRN\nDAU504\nDCGUSA\nDCDNONE\nDCBB\nDCENONE\n
        """
        let license = try parser.parse(payload)

        XCTAssertEqual(license.firstName, "MARIA")
        XCTAssertEqual(license.lastName, "JONES")
        XCTAssertEqual(license.middleName, "LEE")
        XCTAssertEqual(license.dateOfBirth, "03/22/1985")
        XCTAssertEqual(license.state, "NY")
        XCTAssertEqual(license.sex, "Female")
        XCTAssertEqual(license.eyeColor, "Brown")
        XCTAssertEqual(license.height, "5'4\"")
        XCTAssertEqual(license.restrictions, "B")
    }

    func testModernPayload_Texas() throws {
        let payload = """
        @\n\n\u{1e}\rANSI 636015080002DL00410477ZT05190089DLDCS\nDCSGARCIA\nDCTCARLOS MIGUEL\nDAD\nDBB07041992\nDBA07042028\nDBD01152023\nDAQ87654321\nDAG789 ELM ST\nDAIHOUSTON\nDAJTX\nDAK770010000\nDBC1\nDAYGRN\nDAU600\nDCGUSA\nDCDC\nDCBNONE\nDCENONE\n
        """
        let license = try parser.parse(payload)

        XCTAssertEqual(license.firstName, "CARLOS MIGUEL")
        XCTAssertEqual(license.lastName, "GARCIA")
        XCTAssertNil(license.middleName) // empty DAD
        XCTAssertEqual(license.state, "TX")
        XCTAssertEqual(license.eyeColor, "Green")
        XCTAssertEqual(license.height, "6'0\"")
    }

    // MARK: - Older AAMVA versions

    func testVersion1_FullNameField() throws {
        // Version 1 uses DAA for full name
        let payload = """
        @\n\n\u{1e}\rANSI 636001010002DL00300201DLDAA\nDAADOE,JANE,MARIE\nDBB12251980\nDBA12252025\nDAQ999888777\nDAG100 OAK AVE\nDAIDENVER\nDAJCO\nDAK802010000\nDBC2\n
        """
        let license = try parser.parse(payload)

        XCTAssertEqual(license.lastName, "DOE")
        XCTAssertEqual(license.firstName, "JANE")
        XCTAssertEqual(license.middleName, "MARIE")
        XCTAssertEqual(license.state, "CO")
    }

    func testVersion3_Payload() throws {
        let payload = """
        @\n\n\u{1e}\rANSI 636000030002DL00300201DLDCS\nDCSO'BRIEN\nDACPATRICK\nDADJAMES\nDBB03171975\nDBA03172026\nDAQD1234567\nDAG200 MAPLE DR\nDAIBOSTON\nDAJMA\nDAK021010000\nDBC1\nDAYHAZ\nDAU511\n
        """
        let license = try parser.parse(payload)

        XCTAssertEqual(license.lastName, "O'BRIEN")
        XCTAssertEqual(license.firstName, "PATRICK")
        XCTAssertEqual(license.eyeColor, "Hazel")
        XCTAssertEqual(license.height, "5'11\"")
    }

    func testVersion5_Payload() throws {
        let payload = """
        @\n\n\u{1e}\rAAMVA636012050002DL00300201DLDCS\nDCSWILLIAMS-JOHNSON\nDACASHLEY\nDADNICOLE\nDBB11111988\nDBA11112025\nDAQW123456789\nDAG55 PINE ST APT 3B\nDAISEATTLE\nDAJWA\nDAK981010000\nDBC2\nDAYBLK\nDAU507\nDCGUSA\n
        """
        let license = try parser.parse(payload)

        XCTAssertEqual(license.lastName, "WILLIAMS-JOHNSON")
        XCTAssertEqual(license.streetAddress, "55 PINE ST APT 3B")
        XCTAssertEqual(license.eyeColor, "Black")
        XCTAssertEqual(license.height, "5'7\"")
    }

    // MARK: - Edge Cases

    func testNonAAMVAPayload_Throws() {
        let payload = "This is just a random shipping label barcode"
        XCTAssertThrowsError(try parser.parse(payload)) { error in
            XCTAssertTrue(error is AAMVAParser.ParseError)
        }
    }

    func testEmptyPayload_Throws() {
        XCTAssertThrowsError(try parser.parse("")) { error in
            XCTAssertTrue(error is AAMVAParser.ParseError)
        }
    }

    func testMissingOptionalFields() throws {
        // Minimal payload with only a few fields
        let payload = """
        @\n\n\u{1e}\rANSI 636001080002DL00300201DLDCS\nDCSBROWN\nDACDAVID\nDBB05051995\nDAQX99999\n
        """
        let license = try parser.parse(payload)

        XCTAssertEqual(license.firstName, "DAVID")
        XCTAssertEqual(license.lastName, "BROWN")
        XCTAssertNil(license.middleName)
        XCTAssertNil(license.streetAddress)
        XCTAssertNil(license.eyeColor)
        XCTAssertNil(license.height)
        XCTAssertNil(license.endorsements)
    }

    func testExpiredLicense() throws {
        let payload = """
        @\n\n\u{1e}\rANSI 636001080002DL00300201DLDCS\nDCSEXPIRED\nDACTEST\nDBB01011980\nDBA01012020\nDAQE11111\n
        """
        let license = try parser.parse(payload)

        XCTAssertTrue(license.isExpired)
    }

    func testNotExpiredLicense() throws {
        let payload = """
        @\n\n\u{1e}\rANSI 636001080002DL00300201DLDCS\nDCSVALID\nDACTEST\nDBB01011990\nDBA01012035\nDAQV22222\n
        """
        let license = try parser.parse(payload)

        XCTAssertFalse(license.isExpired)
    }

    func testPostalCodeTrimming() throws {
        let payload = """
        @\n\n\u{1e}\rANSI 636001080002DL00300201DLDCS\nDCSTEST\nDACTEST\nDAK95814     \nDAQZ33333\n
        """
        let license = try parser.parse(payload)

        XCTAssertEqual(license.postalCode, "95814")
    }

    func testSexNotSpecified() throws {
        let payload = """
        @\n\n\u{1e}\rANSI 636001080002DL00300201DLDCS\nDCSTEST\nDACTEST\nDBC9\nDAQN44444\n
        """
        let license = try parser.parse(payload)

        XCTAssertEqual(license.sex, "Not Specified")
    }

    func testUnknownFieldsCollected() throws {
        let payload = """
        @\n\n\u{1e}\rANSI 636001080002DL00300201DLDCS\nDCSTEST\nDACTEST\nDAQU55555\nZCAFOOBAR\nZCBBAZQUX\n
        """
        let license = try parser.parse(payload)

        XCTAssertFalse(license.otherFields.isEmpty)
    }
}

// MARK: - Field Definition Tests

final class AAMVAFieldDefinitionTests: XCTestCase {

    func testSexDecoding() {
        XCTAssertEqual(AAMVAFieldDefinitions.decodeSex("1"), "Male")
        XCTAssertEqual(AAMVAFieldDefinitions.decodeSex("2"), "Female")
        XCTAssertEqual(AAMVAFieldDefinitions.decodeSex("9"), "Not Specified")
        XCTAssertEqual(AAMVAFieldDefinitions.decodeSex("X"), "X")
    }

    func testEyeColorDecoding() {
        XCTAssertEqual(AAMVAFieldDefinitions.decodeEyeColor("BLU"), "Blue")
        XCTAssertEqual(AAMVAFieldDefinitions.decodeEyeColor("BRN"), "Brown")
        XCTAssertEqual(AAMVAFieldDefinitions.decodeEyeColor("GRN"), "Green")
        XCTAssertEqual(AAMVAFieldDefinitions.decodeEyeColor("HAZ"), "Hazel")
        XCTAssertEqual(AAMVAFieldDefinitions.decodeEyeColor("BLK"), "Black")
        XCTAssertEqual(AAMVAFieldDefinitions.decodeEyeColor("GRY"), "Gray")
        XCTAssertEqual(AAMVAFieldDefinitions.decodeEyeColor("blu"), "Blue") // case insensitive
    }

    func testHeightDecoding_ThreeDigit() {
        XCTAssertEqual(AAMVAFieldDefinitions.decodeHeight("510"), "5'10\"")
        XCTAssertEqual(AAMVAFieldDefinitions.decodeHeight("600"), "6'0\"")
        XCTAssertEqual(AAMVAFieldDefinitions.decodeHeight("504"), "5'4\"")
        XCTAssertEqual(AAMVAFieldDefinitions.decodeHeight("511"), "5'11\"")
    }

    func testHeightDecoding_WithInSuffix() {
        XCTAssertEqual(AAMVAFieldDefinitions.decodeHeight("70in"), "5'10\"")
        XCTAssertEqual(AAMVAFieldDefinitions.decodeHeight("64IN"), "5'4\"")
    }

    func testHeightDecoding_Metric() {
        XCTAssertEqual(AAMVAFieldDefinitions.decodeHeight("178cm"), "178cm")
        XCTAssertEqual(AAMVAFieldDefinitions.decodeHeight("165CM"), "165CM")
    }

    func testDateFormatting() {
        XCTAssertEqual(AAMVAFieldDefinitions.formatDate("01151990"), "01/15/1990")
        XCTAssertEqual(AAMVAFieldDefinitions.formatDate("12251980"), "12/25/1980")
        XCTAssertEqual(AAMVAFieldDefinitions.formatDate("07042000"), "07/04/2000")
        XCTAssertNil(AAMVAFieldDefinitions.formatDate("invalid"))
        XCTAssertNil(AAMVAFieldDefinitions.formatDate("13011990")) // invalid month
        XCTAssertNil(AAMVAFieldDefinitions.formatDate("0132199")) // too short
    }

    func testDisplayLabelsExistForRequiredFields() {
        let requiredIDs = ["DAC", "DCT", "DCS", "DAD", "DBB", "DBA", "DBD", "DAQ",
                           "DAG", "DAI", "DAJ", "DAK", "DBC", "DAY", "DAU", "DCG",
                           "DCD", "DCB", "DCE", "DDC"]
        for id in requiredIDs {
            XCTAssertNotNil(AAMVAFieldDefinitions.displayLabels[id],
                            "Missing display label for required field \(id)")
        }
    }
}
