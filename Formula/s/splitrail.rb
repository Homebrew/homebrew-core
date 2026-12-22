class Splitrail < Formula
  desc "Real-time token usage tracker and cost monitor for CLI coding agents"
  homepage "https://splitrail.dev/"
  url "https://github.com/Piebald-AI/splitrail/archive/refs/tags/v3.13.3.tar.gz"
  sha256 "5d465644a111f9a9bde216b35f7f7418ab64d3484bc5eb6cede0bb142cd3c827"
  license "MIT"
  head "https://github.com/Piebald-AI/splitrail.git", branch: "main"

  bottle do
    manifest_sha256 "6a7c40a414f390275fb9fee9f7962eb72120a4e5ddfcbb9183f649dfa2eb33a5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6e40793874208c4d608d01332c7045ef348b154e86d4900d77057b6ee51f239a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d8460c555ae8c03fffbcf6c62f400ee8dbf2e6bd021a4cdcc86bd78701856530"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b4b2344a1b88aec6318a0d6d9cd5f74ee60030003e558e8fbd9511593bcdb2ce"
    sha256 cellar: :any,                 arm64_linux:       "19bcb3a893cfb2295c2e591650deb7017318ff3dd0a721f133934079cb4ce703"
    sha256 cellar: :any,                 x86_64_linux:      "ed714a241391beece9f36e4eb96be36317cabe4cedccb299acd5ac97cec6db97"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/splitrail --version")

    output = shell_output("#{bin}/splitrail config init")
    assert_match "Created default configuration file", output
    assert_match "[server]", (testpath/".splitrail.toml").read
  end
end
