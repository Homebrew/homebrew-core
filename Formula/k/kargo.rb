class Kargo < Formula
  desc "Multi-Stage GitOps Continuous Promotion"
  homepage "https://kargo.io/"
  url "https://github.com/akuity/kargo/archive/refs/tags/v1.12.10.tar.gz"
  sha256 "eaa8d5ddf134136d91186eb9df7ae2261bdd2e2193c231234db1d3d57d1ea41e"
  license "Apache-2.0"
  head "https://github.com/akuity/kargo.git", branch: "main"

  bottle do
    manifest_sha256 "4c26c591da7959054f9dc8f7bead3be8f72bb7b1e4e7bbd85a6879049aa119d9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9c325fc3babd88f0d51a99c696287336a54c5725b133be89abe616385aa4089e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "adf629be0f3cc87136ff94ee718b66a3dc83b5fc406f097a7c46c2c156f71a95"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fd8116f46882d15f32da261ee88f733f3a7acbd0f74d5e75e5c069940191b00c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1ba035f7c43dbabcfe5c22cd2cd53dd57ce36cc4dec2c4bd1c66be8c54aac31f"
    sha256 cellar: :any,                 x86_64_linux:      "fa638427296532a87d67029f7064842804fba42d103c930aa88a30a6739c2344"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/akuity/kargo/pkg/x/version.version=#{version}
      -X github.com/akuity/kargo/pkg/x/version.buildDate=#{time.iso8601}
      -X github.com/akuity/kargo/pkg/x/version.gitCommit=#{tap.user}
      -X github.com/akuity/kargo/pkg/x/version.gitTreeState=clean
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/cli"

    generate_completions_from_executable(bin/"kargo", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kargo version")

    assert_match "kind: CLIConfig", shell_output("#{bin}/kargo config view")
  end
end
