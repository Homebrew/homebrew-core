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
    manifest_sha256 "226f3e9e4e69f86be9ecf3d048ea6460be4552fb72c5db2bd2144049df674262"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "401dcc52d922f874603c0090589207508fcd53c13bed1cabcf4599b904f526d6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "401dcc52d922f874603c0090589207508fcd53c13bed1cabcf4599b904f526d6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "401dcc52d922f874603c0090589207508fcd53c13bed1cabcf4599b904f526d6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9ae58bde5efa5202147c55b7972cb0d3be92c45287a15acfcbf5c85bfdd79d25"
    sha256 cellar: :any,                 x86_64_linux:      "6e8ae27a98e5b5ed5ca86518c401b25a01ba47524485a5be3e493b2ecd50f6cc"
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
