class Kargo < Formula
  desc "Multi-Stage GitOps Continuous Promotion"
  homepage "https://kargo.io/"
  url "https://github.com/akuity/kargo/archive/refs/tags/v1.12.10.tar.gz"
  sha256 "eaa8d5ddf134136d91186eb9df7ae2261bdd2e2193c231234db1d3d57d1ea41e"
  license "Apache-2.0"
  head "https://github.com/akuity/kargo.git", branch: "main"

  bottle do
    manifest_sha256 "0125d092cef9ec20dbc67d21c760d7dfc74dc6559ab64040df8f3475e720f149"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7e50ab839f89381e87e13ae3bffa319103c8956a856f845f1ed304e5840330a7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f0d894f33b66f948e2864206c9ae784ddefa23ddd5f4b0543dd46dd686aca758"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "df138a153acfe227cd3ba210d84a17ade4e3d7d2fa15435dcf80a3f30db8d712"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "79af57387cc734b4dfac92ae703c2c2b69f3b4d02a09e09b053229cd3a262735"
    sha256 cellar: :any,                 x86_64_linux:      "172720b8c611663913be55f033af36f54c8b20e79c054e46923247dc95d35707"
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
