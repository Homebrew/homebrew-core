class Kargo < Formula
  desc "Multi-Stage GitOps Continuous Promotion"
  homepage "https://kargo.io/"
  url "https://github.com/akuity/kargo/archive/refs/tags/v1.12.8.tar.gz"
  sha256 "5fa08f2678f980206f89a443e0f11ba633066581eefbd499c8a557533eb76590"
  license "Apache-2.0"
  head "https://github.com/akuity/kargo.git", branch: "main"

  bottle do
    manifest_sha256 "482a1b230deaaf4891482654b4a149900872b9562ffc789c2fc21795114a7f43"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6e617d0ff4b59b2e96ecc8fd4dbdfc389fdd64da3fd044779343d54fb7fb24cc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b85800bbea56697c521224140f75dd93db1c86a168926467d87221bce46d567d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2d682eea573a2416e944ec1ce09dcaed44fadcdcfd533776b6aa72c597fe2c70"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "01329b10aab333d0d32e2115400ceb7e3e27e569f1668b6741f1e477dd18aa97"
    sha256 cellar: :any,                 x86_64_linux:      "180e22e7a9ebebcc9db3578f0faf39d5feb490cc4b34de86bf63ef45ed286e71"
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
