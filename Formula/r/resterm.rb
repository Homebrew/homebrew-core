class Resterm < Formula
  desc "Terminal client for .http/.rest files with HTTP, GraphQL, and gRPC support"
  homepage "https://github.com/unkn0wn-root/resterm"
  url "https://github.com/unkn0wn-root/resterm/archive/refs/tags/v1.20.0.tar.gz"
  sha256 "640717c40ac2f0a6098d3425ae1f6dc0c54e9268a46549d446353c3ffd2a7968"
  license "Apache-2.0"
  head "https://github.com/unkn0wn-root/resterm.git", branch: "main"

  bottle do
    manifest_sha256 "e0f9d0098b9c8e55e4804d90e6499290481eb9d33b25957d7f2b03b47cef8c35"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a300be86daa707063166a957e9bf40f377a8adcebe492ac4ec99b6c9b7accf85"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a300be86daa707063166a957e9bf40f377a8adcebe492ac4ec99b6c9b7accf85"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a300be86daa707063166a957e9bf40f377a8adcebe492ac4ec99b6c9b7accf85"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1cb6116fdb2e22264bed54a51d10a4e3a5d32f2594116f27523e0360a9dc0f25"
    sha256 cellar: :any,                 x86_64_linux:      "027a32fb954759d81e01613096069b5ef7b52fc9c6d64c22ca855940c834b2d3"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd/resterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/resterm -version")

    (testpath/"openapi.yml").write <<~YAML
      openapi: 3.0.0
      info:
        title: Test API
        version: 1.0.0
        description: A simple test API
      servers:
        - url: https://api.example.com
          description: Production server
      paths:
        /ping:
          get:
            summary: Ping endpoint
            operationId: ping
            responses:
              "200":
                description: Successful response
                content:
                  application/json:
                    schema:
                      type: object
                      properties:
                        message:
                          type: string
                          example: "pong"
      components:
        schemas:
          PingResponse:
            type: object
            properties:
              message:
                type: string
    YAML

    system bin/"resterm", "--from-openapi", testpath/"openapi.yml",
                          "--http-out",     testpath/"out.http",
                          "--openapi-base-var", "apiBase",
                          "--openapi-server-index", "0"

    assert_match "GET {{apiBase}}/ping", (testpath/"out.http").read
  end
end
