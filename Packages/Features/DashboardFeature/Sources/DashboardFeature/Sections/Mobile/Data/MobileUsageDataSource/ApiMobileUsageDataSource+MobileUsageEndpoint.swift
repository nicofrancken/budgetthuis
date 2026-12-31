import Foundation
import NetworkingInterfaces

extension ApiMobileUsageDataSource {
    /// The mobile usage endpoint of the API: the request and the shape of its response.
    enum MobileUsageEndpoint {
        /// `GET <base>/v1/mobile-usage`
        enum Get {
            struct Request: APIRequest, APIRequestResponseDecoding {
                typealias Response = MobileUsageEndpoint.Get.Response
                
                let baseURL: URL
                var url: URL { baseURL.appending(path: "v1/mobile-usage") }
            }
            
            /// Wire format: `{ "customer": { "subscriptions": [...] } }`.
            struct Response: Decodable, Sendable {
                struct Customer: Decodable, Sendable {
                    let subscriptions: [MobileSubscriptionDTO]
                }
                
                let customer: Customer
                
                var data: MobileUsageDataDTO {
                    MobileUsageDataDTO(subscriptions: customer.subscriptions)
                }
            }
        }
    }
}
