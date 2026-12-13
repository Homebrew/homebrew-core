class Certgraph < Formula
  desc "Crawl the graph of certificate Alternate Names"
  homepage "https://lanrat.github.io/certgraph/"
  url "https://github.com/lanrat/certgraph/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "9de80fc57d78ef1cab9681de1bac09c00c6a6dd0e03c9e0906aa6c4cec1ebd39"
  license "GPL-2.0-or-later"
  version_scheme 1
  head "https://github.com/lanrat/certgraph.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "2f5fad7b45ed99f7bea91f422fb5f83b364d510bd52e8d1dd06c85f4f57b498b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c15573064d15a0d1608b1ee9bd7766c28acc7852a62f5c9575202fce1d6ed0f7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c15573064d15a0d1608b1ee9bd7766c28acc7852a62f5c9575202fce1d6ed0f7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c15573064d15a0d1608b1ee9bd7766c28acc7852a62f5c9575202fce1d6ed0f7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "54c3056d1ac9ef5d7abb9fb01e8fba94e15c7a7b254ec30aa1aee13c3c5825a7"
    sha256 cellar: :any,                 x86_64_linux:      "bd653f949c009c588a2401c639621b6ffafeac03297daeb5c06e243262044d88"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
  end

  test do
    output = shell_output("#{bin}/certgraph github.io")
    assert_match "githubusercontent.com", output
    assert_match "pages.github.com", output

    assert_match version.to_s, shell_output("#{bin}/certgraph --version")
  end
end
