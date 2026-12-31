class OsctrlMcp < Formula
  desc "Fast and efficient osquery management"
  homepage "https://docs.osctrl.net/components/osctrl-mcp/"
  url "https://github.com/jmpsec/osctrl/archive/refs/tags/v0.7.3.tar.gz"
  sha256 "f430000a2570912231b16cd6bcdd3495c300d735d5b273124bc639dc6177f5eb"
  license "MIT"
  head "https://github.com/jmpsec/osctrl.git", branch: "develop"

  bottle do
    manifest_sha256 "680bcb007f1c40ff45d178db1d95f769470efde095d9ce86732b9998c5799c2d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6d7d2158857c6aeac886802c96192ace0a57c2a3c6c2be3d96b9c20cc7d5229c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bd5bb9ee2ee31d3c367394642b47e68b6582cbf702917dbeb9c6d3f144d63606"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "176fa1b5bc33051046b840a6fcf58c6d8a7645a38c344cf0e786575d0050d2d0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2e0c411c041ddce918f928c923826c10eb87e8a3a4f2504a684c9f5b4d0eaef2"
    sha256 cellar: :any,                 x86_64_linux:      "5ebf25e0d23662800251206565ff25d5899b33ce1eb77c7a7a2abd16c3198786"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    commit = build.head? ? Utils.git_head : Utils::Git.get_tar_commit_id(cached_download)
    ldflags = %W[
      -X main.buildVersion=#{version}
      -X main.buildCommit=#{commit}
      -X main.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/mcp"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/osctrl-mcp --version")

    output = shell_output("#{bin}/osctrl-mcp --api-url aaa 2>&1", 1)
    assert_match "no API token", output
  end
end
