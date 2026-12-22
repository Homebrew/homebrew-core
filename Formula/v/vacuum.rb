class Vacuum < Formula
  desc "World's fastest OpenAPI & Swagger linter"
  homepage "https://quobix.com/vacuum/"
  url "https://github.com/daveshanley/vacuum/archive/refs/tags/v0.43.2.tar.gz"
  sha256 "4100032de6da1660d27fc1168128dfd84fb0a1f3be3574b4b9b2811d5dfbda36"
  license "MIT"
  head "https://github.com/daveshanley/vacuum.git", branch: "main"

  bottle do
    manifest_sha256 "7121e29e90074e61079c99a36cad7ae88e450feba49c3b5493ba8a154ba3b9fc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a2c6124371e56943b0f3ddc01da6bfc7c19c8d049c1750e4f946d83c2aecf1a8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8ef857167613c8c507fc6120dd38b1b86bf1ff1e20654b1f9ca3c25b2ac4740f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b5d89a6815e90a1e72524d36857e792fb9a07267de3cadb71bf7763dc5027da5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9e34c5517882e95e01ea4eafc0ad270a49cad5af53205f9b48ba9c1b20894054"
    sha256 cellar: :any,                 x86_64_linux:      "e0bee22c9851d5bb516bb6087e25b5c6713cae0b305ac808ffc7c5adc281bedd"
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
