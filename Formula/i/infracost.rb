class Infracost < Formula
  desc "Cost estimates for Terraform, Terragrunt, and CloudFormation"
  homepage "https://www.infracost.io/docs/"
  url "https://github.com/infracost/cli/archive/refs/tags/v2.23.0.tar.gz"
  sha256 "1e88eccaf0ba4110e6f2ddc7870798e88d02864bad01cc39f2fa2cb40c8a95d2"
  license "Apache-2.0"
  head "https://github.com/infracost/cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1fa7cc71cb8268e3c00e26e2d7bb8751c3aeece486e018c91f09e4c14f57cc2f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "26fbddb55300b50ef4e5ad616628a79f2b445178ce7272a86547a52708f31f1b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "26fbddb55300b50ef4e5ad616628a79f2b445178ce7272a86547a52708f31f1b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "26fbddb55300b50ef4e5ad616628a79f2b445178ce7272a86547a52708f31f1b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "66a4ddad7045ecdbbb7f3c2ff616a25ca8ed17f80e8dafba53a9e0636e99b0f7"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "aa471760c3290d5079fb119b40d25ce0fb97920438ef8041539c4657f232cdd4"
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
