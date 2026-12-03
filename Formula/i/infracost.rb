class Infracost < Formula
  desc "Cost estimates for Terraform, Terragrunt, and CloudFormation"
  homepage "https://www.infracost.io/docs/"
  url "https://github.com/infracost/cli/archive/refs/tags/v2.22.1.tar.gz"
  sha256 "7a1438d4bebb924f8f57498ec9c65bb79271b2113789a79c3cd1e5567947d1c0"
  license "Apache-2.0"
  head "https://github.com/infracost/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "5db4dffaec0ad7abd50467eda7ca14e514939cc2bb710ae7b3009e8328e7f59a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "211421f63b46e0ab7febc4ce08d1330f216f7c46549e924b3d829a159c81fe14"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "211421f63b46e0ab7febc4ce08d1330f216f7c46549e924b3d829a159c81fe14"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "211421f63b46e0ab7febc4ce08d1330f216f7c46549e924b3d829a159c81fe14"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a6ca97d26848f252469f5ab3c5dba35991f8c5529d728c38acdce88d73dfe746"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ac6205be85da1d3abe52f370f03798fea058d1b8559743d392d72cbfb4390b15"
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
