class Usage < Formula
  desc "Tool for working with usage-spec CLIs"
  homepage "https://usage.jdx.dev/"
  url "https://github.com/jdx/usage/archive/refs/tags/v7.6.0.tar.gz"
  sha256 "df408e5e904475af2f0bc83f535bf5ebf042a47af4faab2372bf2da928201371"
  license "MIT"
  compatibility_version 1
  head "https://github.com/jdx/usage.git", branch: "main"

  bottle do
    manifest_sha256 "c2893b3905aedc8b69d22fdf969bc25a73c1cd265db08eee2db5d1d064ba7dcf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "060a6226e6b076c9de9b58a7289db4669a13399d1e5f4a48e0503a264e2e713a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d3e762a1e661b461fcedee999dcb79c1133f19f476be7260e12640aa509dfc91"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1777457f5f461667f43192643b1ea9ab6ef5f8a27b9710cb5ebe9441f621b114"
    sha256 cellar: :any,                 arm64_linux:       "f1ce79cca5c7483a820040406ffdd808311c25429546b1cdc95072bbdc337450"
    sha256 cellar: :any,                 x86_64_linux:      "54ca05d522ed25292304a42760d756179d17015391bbf48f491fe8dc6fa180d6"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "cli")
    man1.install "cli/assets/usage.1"
    generate_completions_from_executable(bin/"usage", "--completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/usage --version").chomp
    assert_equal "--foo", shell_output("#{bin}/usage complete-word --spec 'flag \"--foo\"' -- --f").chomp
  end
end
