class Infracost < Formula
  desc "Cost estimates for Terraform, Terragrunt, and CloudFormation"
  homepage "https://www.infracost.io/docs/"
  url "https://github.com/infracost/cli/archive/refs/tags/v2.22.0.tar.gz"
  sha256 "bf568f361227b6d055f5b56dafd2f6d87e594dedf97c25dd03fd1848eea3b506"
  license "Apache-2.0"
  head "https://github.com/infracost/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "883ec6c90d0c38375fa89b24f41fbf9b95db03e1ab6a72d9d32f6e6cabcd33e5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8a6e218c262e2f38b0de7ebab2466e70c1d1ffff409ec1c0fa2954d5c50727e2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8a6e218c262e2f38b0de7ebab2466e70c1d1ffff409ec1c0fa2954d5c50727e2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8a6e218c262e2f38b0de7ebab2466e70c1d1ffff409ec1c0fa2954d5c50727e2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "21d1ecab1ba22edd37e8952e10c500e9f2e85bc9b024f16569724b6b0c8c3193"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6bff6560afe523e757c25d2b37afd54c64c88000e00f529a665786a11688d165"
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
