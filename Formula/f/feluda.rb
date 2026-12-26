class Feluda < Formula
  desc "Detect license usage restrictions in your project"
  homepage "https://github.com/anistark/feluda"
  url "https://github.com/anistark/feluda/archive/refs/tags/v1.19.0.tar.gz"
  sha256 "d2f1a5e008ae485c94b92a4ac3e6b9b2bc4a9118efc458fabffca39e07292d8b"
  license "MIT"
  head "https://github.com/anistark/feluda.git", branch: "main"

  # Upstream creates releases that use a stable tag (e.g., `v1.2.3`) but are
  # labeled as "pre-release" on GitHub before the version is released, so it's
  # necessary to use the `GithubLatest` strategy.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "99db661140663c98045ab5b26cc28d813116e573ec72de514644a276c145ba6d"
    sha256 cellar: :any, arm64_golden_gate: "acf7739af67c5f93d44ffd6f1f39ffbce3f34bdfda75d73fe196bf681f120b33"
    sha256 cellar: :any, arm64_tahoe:       "9d0ead4c0c57c45de1884b2a9af71e183e1f46d8f73bb83a54b219db44b887e4"
    sha256 cellar: :any, arm64_sequoia:     "52047723786071671a6f6e2ae1a7cb06cb5f29d244d6756592d45ad19e0150ed"
    sha256 cellar: :any, arm64_linux:       "c6f69f46338dcb1d770e3ed9e00de7cb021e1345f5154a14301d8964fbfcdb50"
    sha256 cellar: :any, x86_64_linux:      "b01f7571b23377befea84feb7df66146f090951285359013731e543c17b5b049"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/feluda --version")

    output = shell_output("#{bin}/feluda --path #{testpath}")
    assert_match "❌ No supported project files found.", output
  end
end
