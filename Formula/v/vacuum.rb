class Vacuum < Formula
  desc "World's fastest OpenAPI & Swagger linter"
  homepage "https://quobix.com/vacuum/"
  url "https://github.com/daveshanley/vacuum/archive/refs/tags/v0.44.0.tar.gz"
  sha256 "87ac07c2b43363cb455939f4662464050f5219c59aa89802608a709893a2399b"
  license "MIT"
  head "https://github.com/daveshanley/vacuum.git", branch: "main"

  bottle do
    manifest_sha256 "952e10387630f75966d93a5b5b63c72161547bfe919ef315d4b938bc8c9c7f6f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8b7decb3b964e7d287125ba2c8c5e7539e8421b8c84be7d6b993c3cb869a9ea2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "acfe35df83db35eb36b0672ef4ae44e44f6f1b0724dd42361736314f8af0fb65"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "49ef73329e0db74d2969e5070b437794add0bbb2640796a793e0a6306b791cdb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "76f2cbc018f3c1189b606b54cee825eae02c3a150c61426db71b67c60b5a0ef6"
    sha256 cellar: :any,                 x86_64_linux:      "7b37bef492dcde7e4ffd5aaca291f590462f87e7e3394dbb8d9709195b98ec13"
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
