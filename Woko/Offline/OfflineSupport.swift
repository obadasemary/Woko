import Foundation

struct OfflineResponse {
    let response: HTTPURLResponse
    let data: Data
}

final class OfflineHTTPStubURLProtocol: URLProtocol {
    static var urls = [URL: OfflineResponse]()
    
    override class func canInit(with request: URLRequest) -> Bool {
        guard let url = request.url else { return false }
        return urls.keys.contains(url)
    }
    
    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        return request
    }
    
    override class func requestIsCacheEquivalent(_: URLRequest, to _: URLRequest) -> Bool {
        return false
    }
    
    override func startLoading() {
        guard let client = self.client, let url = request.url, let stub = OfflineHTTPStubURLProtocol.urls[url] else {
            fatalError()
        }
        
        client.urlProtocol(self, didReceive: stub.response, cacheStoragePolicy: .notAllowed)
        client.urlProtocol(self, didLoad: stub.data)
        client.urlProtocolDidFinishLoading(self)
    }
    
    override func stopLoading() {}
}


func registerOfflineSupport(url: URL, data: Data) {
    
    let response = HTTPURLResponse(
        url: url,
        statusCode: 200,
        httpVersion: nil,
        headerFields: nil
    )!
    
    OfflineHTTPStubURLProtocol
        .urls[url] = OfflineResponse(response: response, data: data)
}
