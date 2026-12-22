class Flowrs < Formula
  desc "TUI application for Apache Airflow"
  homepage "https://github.com/jvanbuel/flowrs"
  url "https://github.com/jvanbuel/flowrs/archive/refs/tags/flowrs-tui-v0.18.3.tar.gz"
  sha256 "9af10461d73864ca4da71b47160126b066fc0a4ca72fbc01282ec06606b25833"
  license "MIT"
  head "https://github.com/jvanbuel/flowrs.git", branch: "main"

  livecheck do
    url :stable
    regex(/^flowrs-tui-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "bf7f1fac92736fac029e346fa8d5ed34722d5d3ca4239785b784c5c5cd12bd1d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "de214cd72d78f87eb29b9f7cd9575607b4d2f6f983ac594fc15c9361469daf86"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9c5b296cced143a4e335254ea33150740c2ce343200dac5b1e405c071a231b80"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bf5cc9d710fc64289bda6cf25f7529fd2ec0b2e0b75e466c707172cf4a8d629e"
    sha256 cellar: :any,                 arm64_linux:       "6085c78bc0f1077ceb7dde6900a25fc07fc67937ef7bddb8e6731ce239556456"
    sha256 cellar: :any,                 x86_64_linux:      "8791adf9cb03431050a603a81f686004948ba9e7ce35bf827e66f069653327d5"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/flowrs --version")
    assert_match "No servers found in the config file", shell_output("#{bin}/flowrs config list")
  end
end
