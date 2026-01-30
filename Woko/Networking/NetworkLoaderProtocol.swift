import Foundation

public protocol NetworkLoaderProtocol {

  func load<A>(
    _ e: Endpoint<A>,
    onComplete: @escaping (Result<A, Error>) -> ()
  ) -> URLSessionDataTaskProtocol

  @available(iOS 13.0, *)
  func load<A>(_ e: Endpoint<A>) async throws -> A
}

extension URLSession: NetworkLoaderProtocol {
  
  /// Loads an endpoint by creating (and directly resuming) a data task.
  ///
  /// - Parameters:
  ///   - endpoint: The endpoint.
  ///   - onComplete: The completion handler.
  /// - Returns: The data task.
  @discardableResult
  public func load<A>(
    _ endpoint: Endpoint<A>,
    onComplete: @escaping (Result<A, Error>) -> ()
  ) -> URLSessionDataTaskProtocol {
    
    let request = self.getRequest(endpoint)
    let task = dataTask(with: request, completionHandler: { data, response, error in
      if let error = error {
        onComplete(.failure(error))
        return
      }
      
      guard let response = response as? HTTPURLResponse else {
        onComplete(.failure(UnknownError()))
        return
      }
      
      guard endpoint.expectedStatusCode(response.statusCode) else {
        onComplete(.failure(WrongStatusCodeError(statusCode: response.statusCode, response: response, responseBody: data)))
        return
      }
      
      onComplete(endpoint.parse(data))
    })
    task.resume()
    return task
  }
  
  /// Loads an endpoint using async/await.
  ///
  /// - Parameters:
  ///   - endpoint: The endpoint.
  /// - Returns: The parsed response.
  /// - Throws: An error if the request fails.
  @available(iOS 13.0, *)
  public func load<A>(_ endpoint: Endpoint<A>) async throws -> A {
    let request = self.getRequest(endpoint)

    let (data, response) = try await data(for: request)

    guard let httpResponse = response as? HTTPURLResponse else {
      throw UnknownError()
    }

    guard endpoint.expectedStatusCode(httpResponse.statusCode) else {
      throw WrongStatusCodeError(statusCode: httpResponse.statusCode, response: httpResponse, responseBody: data)
    }

    return try endpoint.parse(data).get()
  }

  private func getRequest<A>(_ endpoint: Endpoint<A>) -> URLRequest {
    var requestUrl : URL

    if endpoint.query.isEmpty {
      requestUrl = endpoint.url
    } else {
      var comps = URLComponents(url: endpoint.url, resolvingAgainstBaseURL: true)!
      comps.queryItems = comps.queryItems ?? []
      comps.queryItems!.append(contentsOf: endpoint.query.map { URLQueryItem(name: $0.0, value: $0.1) })
      requestUrl = comps.url!
    }

    var request = URLRequest(url: requestUrl)

    if let a = endpoint.accept {
      request.setValue(a.rawValue, forHTTPHeaderField: "Accept")
    }

    if let ct = endpoint.contentType {
      request.setValue(ct.rawValue, forHTTPHeaderField: "Content-Type")
    }

    for (key, value) in endpoint.headers {
      request.setValue(value, forHTTPHeaderField: key)
    }

    request.timeoutInterval = endpoint.timeOutInterval
    request.httpMethod = endpoint.method.rawValue

    return request
  }
}

#if canImport(Combine)
import Combine

@available(iOS 13, macOS 10.15, watchOS 6, tvOS 13, *)
extension URLSession {
  
  /// Returns a publisher that wraps a URL session data task for a given Endpoint.
  ///
  /// - Parameters:
  ///   - endpoint: The endpoint.
  /// - Returns: The publisher of a dataTask.
  public func load<A, S:Scheduler>(_ endpoint: Endpoint<A>, on scheduler: S) -> AnyPublisher<A, Error> {
    let r = self.getRequest(endpoint)
    return dataTaskPublisher(for: r)
      .subscribe(on: scheduler)
      .tryMap { data, resp in
        guard let h = resp as? HTTPURLResponse else {
          throw UnknownError()
        }
        
        guard endpoint.expectedStatusCode(h.statusCode) else {
          throw WrongStatusCodeError(statusCode: h.statusCode, response: h, responseBody: data)
        }
        
        return try endpoint.parse(data).get()
      }
      .eraseToAnyPublisher()
  }
}
#endif
