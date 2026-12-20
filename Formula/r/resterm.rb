class Resterm < Formula
  desc "Terminal client for .http/.rest files with HTTP, GraphQL, and gRPC support"
  homepage "https://github.com/unkn0wn-root/resterm"
  url "https://github.com/unkn0wn-root/resterm/archive/refs/tags/v1.19.0.tar.gz"
  sha256 "682007cd55e97cc9ded846c34d98f20b21d470fc1652ab0b8d07c59f064a865f"
  license "Apache-2.0"
  head "https://github.com/unkn0wn-root/resterm.git", branch: "main"

  bottle do
    manifest_sha256 "7a47cffc8b1b15c61a56bffb7f667f54aabcda0664e2c3a2645fe505e8ebf77e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5f945a330e56c038e8b27ab1787639ea7ab385c65ef64ef64c13c83381ddd3b0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5f945a330e56c038e8b27ab1787639ea7ab385c65ef64ef64c13c83381ddd3b0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5f945a330e56c038e8b27ab1787639ea7ab385c65ef64ef64c13c83381ddd3b0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a2b543386ad374bcf1b128a3c3303dd794fb507406138d10e14f7cf385c0a830"
    sha256 cellar: :any,                 x86_64_linux:      "40792c49a985ea497098748a00f6c265fedf430c067f4c5d45dee8b03cfdd89a"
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
