class Resterm < Formula
  desc "Terminal client for .http/.rest files with HTTP, GraphQL, and gRPC support"
  homepage "https://github.com/unkn0wn-root/resterm"
  url "https://github.com/unkn0wn-root/resterm/archive/refs/tags/v1.18.3.tar.gz"
  sha256 "1153e2d7726637e246b0c5a92dfffe9bd8e441bf7b6caf2a23b9928ebf817bfd"
  license "Apache-2.0"
  head "https://github.com/unkn0wn-root/resterm.git", branch: "main"

  bottle do
    manifest_sha256 "61d04b5b30be6af1664ce490fefe193798e1f146e6ef732b5d39d2af5815ed54"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5685da11c48b428395398248559a3522c9d146759d95e078f993945d7c10b719"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5685da11c48b428395398248559a3522c9d146759d95e078f993945d7c10b719"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5685da11c48b428395398248559a3522c9d146759d95e078f993945d7c10b719"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c90c3a1e272ce46cb477a1ac0e6e8d7d47f9520bc4fe1a1550b331fd5679c841"
    sha256 cellar: :any,                 x86_64_linux:      "9d59d0efc31bee991f981fbf93ec1843a6f758a631fc3414ef7d92403292151f"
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
