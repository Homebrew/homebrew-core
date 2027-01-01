class Topgrade < Formula
  desc "Upgrade all the things"
  homepage "https://github.com/topgrade-rs/topgrade"
  url "https://github.com/topgrade-rs/topgrade/archive/refs/tags/v18.1.1.tar.gz"
  sha256 "b0837ee1053b3733a78d65036dd3ebd0745054b90c8a1322544459d180410a34"
  license "GPL-3.0-or-later"
  head "https://github.com/topgrade-rs/topgrade.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "c6814070a860964d3d1ee47d4b261871d506c8fa7b7149223de97ae422c0cf3c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4a5e54e87175f3076b12e518f3bbc4dbf9f16996db9d3cdfc43669e4e6529768"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fb14eaaba2276163c36cf065af47c5015b1e5b8f02c5e3635efb04d736c3e291"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ad1e6e3d3706648ef6e9666404745d6fb19229ef519a993f5f75fe8ad9be369d"
    sha256 cellar: :any,                 arm64_linux:       "05dfcb129b3d0b46f824283c8626a48927c824e81b769133e21b59056228c386"
    sha256 cellar: :any,                 x86_64_linux:      "156a4b78ae791a0a92e32814ea417ad53622a8cc4b540d97806ab711b3dbfaf0"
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
