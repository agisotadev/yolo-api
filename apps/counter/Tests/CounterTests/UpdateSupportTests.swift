import XCTest
@testable import Counter

final class UpdateSupportTests: XCTestCase {
  func testVersionCompare() {
    XCTAssertTrue(Version("1.2.3")! < Version("1.2.4")!)
    XCTAssertTrue(Version("1.2.3")! > Version("1.2.2")!)
    XCTAssertTrue(Version("1.2.0")! == Version("1.2")!)
  }

  func testAssetNameForArch() {
    XCTAssertEqual(UpdateAssetSelector.assetName(for: .arm64), "counter-arm64.dmg")
    XCTAssertEqual(UpdateAssetSelector.assetName(for: .x86_64), "counter-x86_64.dmg")
  }
}
