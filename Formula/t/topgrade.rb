class Topgrade < Formula
  desc "Upgrade all the things"
  homepage "https://github.com/topgrade-rs/topgrade"
  url "https://github.com/topgrade-rs/topgrade/archive/refs/tags/v18.0.0.tar.gz"
  sha256 "402d297a44b72b7d55e095df159386ece843751ff60168e141d839679c1de11e"
  license "GPL-3.0-or-later"
  head "https://github.com/topgrade-rs/topgrade.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "c160b2be9bae6eebf4a02436921533ed752c28cec352f6a8359bdfe94d192c18"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "749aaf4b3e8b7110c5f11a10b0419cb689fa6ed4bf7e68febc9d3a01ff74d56d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b075aca6decdce2c17c6940e9b39a2192da724f29ed5cfc1bb879b5c561eb229"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f39608881ded6b79a59ad6a51d05c00277cddafb9bfae693eda8e58042252906"
    sha256 cellar: :any,                 arm64_linux:       "ce31018a316b6b24f3e69df85488f0d69d93dc2397923e121ab04696268c2674"
    sha256 cellar: :any,                 x86_64_linux:      "5c4f609dc09e34c931a6f400f63f7810ca4ec7e0c597760f89851788d345472a"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"topgrade", "--gen-completion")
    (man1/"topgrade.1").write Utils.safe_popen_read(bin/"topgrade", "--gen-manpage")
  end

  test do
    ENV["TOPGRADE_SKIP_BRKC_NOTIFY"] = "true"
    assert_match version.to_s, shell_output("#{bin}/topgrade --version")

    output = shell_output("#{bin}/topgrade -n --only brew_formula")
    assert_match %r{Dry running: (?:#{HOMEBREW_PREFIX}/bin/)?brew upgrade}o, output
    refute_match(/\sSelf update\s/, output)
  end
end
