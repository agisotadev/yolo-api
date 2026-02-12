import XCTest
@testable import Counter

final class UpdateServiceTests: XCTestCase {
  func testParseLatestRelease() throws {
    let json = """
    {
      "tag_name": "v1.2.3",
      "html_url": "https://github.com/zedmd/Counter/releases/tag/v1.2.3",
      "draft": false,
      "prerelease": false,
      "assets": [
        {"name": "counter-arm64.dmg", "browser_download_url": "https://example.com/counter-arm64.dmg"}
      ]
    }
    """
    let data = Data(json.utf8)
    let release = try UpdateService.Release.decode(from: data)
    XCTAssertEqual(release.tagName, "v1.2.3")
    XCTAssertEqual(release.assets.first?.name, "counter-arm64.dmg")
  }
}
