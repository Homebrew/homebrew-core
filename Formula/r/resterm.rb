class Resterm < Formula
  desc "Terminal client for .http/.rest files with HTTP, GraphQL, and gRPC support"
  homepage "https://github.com/unkn0wn-root/resterm"
  url "https://github.com/unkn0wn-root/resterm/archive/refs/tags/v1.18.4.tar.gz"
  sha256 "4e374143a73446e0f03593cc6a4ca454b4416b90d207621d7c894ef4e9ffaad6"
  license "Apache-2.0"
  head "https://github.com/unkn0wn-root/resterm.git", branch: "main"

  bottle do
    manifest_sha256 "2fa97226c219aadba758cf3ed782ae7a197521ef392e3a2553c81a7349916d23"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "956ccd04c8ea1be0fdddc46306c4cc5f7c2791771530e57866b4663675087bdc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "956ccd04c8ea1be0fdddc46306c4cc5f7c2791771530e57866b4663675087bdc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "956ccd04c8ea1be0fdddc46306c4cc5f7c2791771530e57866b4663675087bdc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e3f89956fc117cf4a9fda0779927b7ff95fdead23005ab2bc7b3eadf274c61c7"
    sha256 cellar: :any,                 x86_64_linux:      "593ee88e91024f4b52009a5eb4a3703a4eda2945cbdfecedce358f86b9cea98d"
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
