import Foundation
import DashboardFeatureMocks
import Testing
@testable import DashboardFeature

/// The payload of the mobile usage endpoint and the DTOs it carries.
struct MobileUsageDataDTOTests {
    private typealias Response = ApiMobileUsageDataSource.MobileUsageEndpoint.Get.Response

    @Test("Decode normal fixture returns DT os")
    func decodeNormalFixtureReturnsDTOs() throws {
        let dto = try decode(Response.self, from: MockFixtures.json(for: .normal)).data
        #expect(dto.subscriptions.count == 2)
        let first = dto.subscriptions[0]
        #expect(first.msisdn == "0612345678")
        #expect(first.bundles.count == 2)
        #expect(first.bundles[0].kind == "data")
        #expect(first.bundles[0].limit == 7000)
        #expect(first.bundles[1].kind == "calling")
        #expect(first.bundles[1].limit == nil)
    }

    @Test("Decode empty fixture returns no subscriptions")
    func decodeEmptyFixtureReturnsNoSubscriptions() throws {
        #expect(try decode(Response.self, from: MockFixtures.json(for: .empty)).data.subscriptions.isEmpty)
    }

    @Test("Decode with unknown values returns raw strings")
    func decodeWithUnknownValuesReturnsRawStrings() throws {
        let json = """
        { "customer": { "subscriptions": [
          { "id": "a", "msisdn": "0611111111", "renewsAt": "not-a-date", "bundles": [
              { "id": "1", "kind": "roaming", "coverage": "world", "unit": "GB", "used": 1, "limit": 2 } ] }
        ] } }
        """
        let response = try decode(Response.self, from: json)
        let bundle = response.data.subscriptions[0].bundles[0]
        #expect(bundle.kind == "roaming")
        #expect(bundle.coverage == "world")
        #expect(bundle.unit == "GB")
        #expect(response.data.subscriptions[0].renewsAt == "not-a-date")
    }

    @Test("Decode when required fields are missing throws decoding error")
    func decodeWhenRequiredFieldsAreMissingThrowsDecodingError() {
        let json = #"{ "customer": { "subscriptions": [ { "id": "a" } ] } }"#
        #expect(throws: DecodingError.self) {
            try decode(Response.self, from: json)
        }
    }

    @Test("Decode with every field returns DTO")
    func decodeWithEveryFieldReturnsDTO() throws {
        let json = """
        { "subscriptions": [
          { "id": "s", "msisdn": "0612345678", "renewsAt": "2027-01-20", "bundles": [
              { "id": "x", "kind": "data", "coverage": "nl_eu", "unit": "MB", "used": 1, "limit": 2 },
              { "id": "y", "kind": "calling", "coverage": "nl_eu", "unit": "MIN", "used": 3, "limit": null } ] }
        ] }
        """
        let decoded = try decode(MobileUsageDataDTO.self, from: json)
        let expected = MobileUsageDataDTO(subscriptions: [
            MobileSubscriptionDTO(id: "s", msisdn: "0612345678", renewsAt: "2027-01-20", bundles: [
                MobileBundleDTO(id: "x", kind: "data", coverage: "nl_eu", unit: "MB", used: 1, limit: 2, dailyUsage: nil),
                MobileBundleDTO(id: "y", kind: "calling", coverage: "nl_eu", unit: "MIN", used: 3, limit: nil, dailyUsage: nil),
            ]),
        ])
        #expect(decoded == expected)
    }

    @Test("Decode for every fixture scenario returns daily usage that adds up to usage", arguments: MockScenario.allCases.filter { $0 != .error })
    func decodeForEveryFixtureScenarioReturnsDailyUsageThatAddsUpToUsage(scenario: MockScenario) throws {
        let response = try decode(Response.self, from: MockFixtures.json(for: scenario))
        for subscription in response.customer.subscriptions {
            for bundle in subscription.bundles {
                let days = try #require(bundle.dailyUsage)
                #expect(!days.isEmpty)
                #expect(days.map(\.used).reduce(0, +) == bundle.used)
            }
        }
    }
    
    /// Decodes JSON the way the API client does.
    private func decode<Value: Decodable>(_ type: Value.Type, from json: String) throws -> Value {
        try JSONDecoder().decode(type, from: Data(json.utf8))
    }
}
