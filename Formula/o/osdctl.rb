class Osdctl < Formula
  desc "CLI tool for managed OpenShift clusters"
  homepage "https://github.com/openshift/osdctl"
  url "https://github.com/openshift/osdctl/archive/refs/tags/v0.69.0.tar.gz"
  sha256 "ee21a799fa9dbff7cde1d2ffae58b5c62f871b9b54881c884000b3f979f8ff27"
  license "Apache-2.0"
  head "https://github.com/openshift/osdctl.git", branch: "master"

  bottle do
    manifest_sha256 "359c002fce45e4a141c5b070d1e809b869d55d06f4cf780cb2daaa633abbd1ce"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "47e36417eea6548bb34bd66af067fc8c1ee07c9584e1474822b674b89882bd8c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "47e36417eea6548bb34bd66af067fc8c1ee07c9584e1474822b674b89882bd8c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "47e36417eea6548bb34bd66af067fc8c1ee07c9584e1474822b674b89882bd8c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dfbbf2b66a9d855cee239dcbf4457a5cdde122dc1e38f6b14e3b7625054ed6af"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "cc1d2073aa21639204f0fd9118aa7066093a47cff80462baf9e942466b626a37"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ENV["GOFLAGS"] = "-mod=readonly"

    ldflags = %W[
      -X github.com/openshift/osdctl/pkg/utils.Version=#{version}
      -X github.com/openshift/osdctl/pkg/utils.InstallMethod=homebrew
    ]

    system "go", "build", *std_go_args(ldflags:)
    generate_completions_from_executable(bin/"osdctl", "--skip-version-check", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/osdctl version")

    assert_match 'Error: required flag(s) "cluster-id" not set',
      shell_output("#{bin}/osdctl --skip-version-check cluster context 2>&1", 1)
  end
end
