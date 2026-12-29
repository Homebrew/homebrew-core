class Resterm < Formula
  desc "Terminal client for .http/.rest files with HTTP, GraphQL, and gRPC support"
  homepage "https://github.com/unkn0wn-root/resterm"
  url "https://github.com/unkn0wn-root/resterm/archive/refs/tags/v1.20.1.tar.gz"
  sha256 "ec724326485182aa90ff2d9acfd1a50ca0a3e0e5b745fbdde1911b51eaee6345"
  license "Apache-2.0"
  head "https://github.com/unkn0wn-root/resterm.git", branch: "main"

  bottle do
    manifest_sha256 "de76452f0a69bf479140829f86c54315b8fb07496aa5aa3db7eef03d6065190b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "13201db6b316a1a0ed9ec6ce1ad14c96a39120ea8c5134f7450bb94354c5cdd3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "13201db6b316a1a0ed9ec6ce1ad14c96a39120ea8c5134f7450bb94354c5cdd3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "13201db6b316a1a0ed9ec6ce1ad14c96a39120ea8c5134f7450bb94354c5cdd3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0f85a72e10e354536d059d1de58f2bb1574203cf0ec00ba61f8152314b374e39"
    sha256 cellar: :any,                 x86_64_linux:      "84a04304b652adca8ca7aac324af492ae5b36031e50656159a5d599cbfb062da"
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
