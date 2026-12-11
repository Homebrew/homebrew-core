class Infracost < Formula
  desc "Cost estimates for Terraform, Terragrunt, and CloudFormation"
  homepage "https://www.infracost.io/docs/"
  url "https://github.com/infracost/cli/archive/refs/tags/v2.24.0.tar.gz"
  sha256 "878f6e17398756f2292827a48bbfdf7eefd6b631c8bb7fc2ab2c370a13ca7864"
  license "Apache-2.0"
  head "https://github.com/infracost/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "fcbb95bbcc1a525eb225e80dabfb204e1f1c6ad7fca9b4df8c7d4942f9fd6ef1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9d2e1a43bb4748ec520ab289a699c278c415cf704aaee6c488e6ea21e55cad43"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9d2e1a43bb4748ec520ab289a699c278c415cf704aaee6c488e6ea21e55cad43"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9d2e1a43bb4748ec520ab289a699c278c415cf704aaee6c488e6ea21e55cad43"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8b9a779d995d461ebe971b4ba9129c1db661c2b83670f6ff48c63819d2da4eff"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "be5876895474294171365f7c0c67eacfed909288d175209105e9dd66f8d17b54"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = "-X github.com/infracost/cli/version.Version=v#{version}"
    system "go", "build", *std_go_args(output: bin/"infracost", ldflags:), "main.go"

    generate_completions_from_executable(bin/"infracost", "completion")
  end

  test do
    assert_match "v#{version}", shell_output("#{bin}/infracost --version 2>&1")

    ENV["INFRACOST_CLI_AUTHENTICATION_TOKEN"] = "dummy"
    output = shell_output("#{bin}/infracost setup --no-color 2>&1", 1)
    assert_match "setup requires interactive login", output
  end
end
