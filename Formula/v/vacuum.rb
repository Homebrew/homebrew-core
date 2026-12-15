class Vacuum < Formula
  desc "World's fastest OpenAPI & Swagger linter"
  homepage "https://quobix.com/vacuum/"
  url "https://github.com/daveshanley/vacuum/archive/refs/tags/v0.43.2.tar.gz"
  sha256 "4100032de6da1660d27fc1168128dfd84fb0a1f3be3574b4b9b2811d5dfbda36"
  license "MIT"
  head "https://github.com/daveshanley/vacuum.git", branch: "main"

  bottle do
    manifest_sha256 "2b1fbd965acf9731d05b18b2ff4a3c95947e1cd64c5ed6081339b899cd4fe28b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "50078a91f75318120c9bccf82720287aad9fc47cf1be91ff93f468c572a5ffb7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1239e4f7d2e220d7c6ba7ec87f3a05d5c9ede21604043e7d3072147579f3bf4d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f5338c20a6b14e4af84697b021b3061b67c994a2064cd9d20c653501d7a27bb1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7f7bf23664b4b96ac2ef1e545e96ca4942f8debff7adbb0eace3a2f703c6963d"
    sha256 cellar: :any,                 x86_64_linux:      "11ace721755106c93b1fac2226677e8fc87dca71570b4e3e16e29f72f208003b"
  end

  depends_on "go" => :build
  depends_on "node" => :build

  deny_network_access!

  def fetch
    cd "html-report/ui" do
      system "npm", "install", *std_npm_args(prefix: false)
    end
    system "go", "mod", "download"
  end

  def install
    cd "html-report/ui" do
      system "npm", "run", "build"
    end

    ldflags = "-X main.version=#{version} -X main.commit=#{tap.user} -X main.date=#{time.iso8601}"
    system "go", "build", *std_go_args(ldflags:, tags: "html_report_ui")

    generate_completions_from_executable(bin/"vacuum", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vacuum version")

    (testpath/"test-openapi.yml").write <<~YAML
      openapi: 3.0.0
      info:
        title: Test API
        version: 1.0.0
      paths:
        /test:
          get:
            responses:
              '200':
                description: Successful response
    YAML

    output = shell_output("#{bin}/vacuum lint #{testpath}/test-openapi.yml 2>&1", 1)
    assert_match "Failed with 2 errors, 3 warnings and 0 informs.", output

    output = shell_output("#{bin}/vacuum html-report 2>&1", 2)
    assert_match "please supply an OpenAPI", output
    assert_match "generate an HTML Report", output
    refute_match "html-report support is not included in this build", output
  end
end
