class Drydock < Formula
  desc "Dashboard for a fleet of Git repositories"
  homepage "https://github.com/yetidevworks/drydock"
  url "https://github.com/yetidevworks/drydock/archive/refs/tags/v1.4.4.tar.gz"
  sha256 "01f068cb848bcbd8c1978261082d5fa35b0480b9d8f6200efc7ad7b7a4ba2761"
  license "MIT"
  head "https://github.com/yetidevworks/drydock.git", branch: "main"

  bottle do
    manifest_sha256 "ff5faae41e5f36da777ff03add330eb031cd6cea9737259c6958c51f0cc8eb95"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9cb271d9939648e74ed62886f2354a4c5da1a35050742148119078806ff49029"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f2e34bad583b9309b7df14d12ceca73015d47c9cb05d9cfc636f0aa715f89722"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ef38923c3784c73b707b894332b18f077ee033c69f02433fc7654e02858752af"
    sha256 cellar: :any,                 arm64_linux:       "e6383a1a890085351598cd43418607ada8e015baa9f7f93bccdd5d1238c87e27"
    sha256 cellar: :any,                 x86_64_linux:      "6fb3b1ce6b2570c673bea75a0f2e64e8e8aed9baec6abdf28de7b46352c1a670"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/drydock")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/drydock --version")

    output = shell_output("#{bin}/drydock config show")
    assert_match 'roots = ["~/Projects"]', output
  end
end
