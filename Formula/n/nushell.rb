class Nushell < Formula
  desc "Modern shell for the GitHub era"
  homepage "https://www.nushell.sh"
  url "https://github.com/nushell/nushell/archive/refs/tags/0.118.0.tar.gz"
  sha256 "0f9513a044e75503b6b34302f12812886d95d260febd4e0c2bbff0060bfb544b"
  license "MIT"
  head "https://github.com/nushell/nushell.git", branch: "main"

  livecheck do
    url :stable
    regex(/v?(\d+(?:[._]\d+)+)/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "57e309e3cd9063ce123a4cb905719f50bd30cdd5ecca9002bd2f35343717654d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d92000474d465af1be280ffde69eabe0abe63f2ca9c009af75d1cfc0e007be64"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f1646c8533dfbfcf33f344fb3f66178a5fb5b6b340f9357a4a68477fb0e3293f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0c269f8f5bec80bf201c782daf569964ed57bf49f33b7ef1121ab08ce3e21851"
    sha256 cellar: :any,                 arm64_linux:       "1a61a91c7ce3f8227a6fcf18738df48b72359ea5c467bc104a29dbb4c27e4bd5"
    sha256 cellar: :any,                 x86_64_linux:      "a54cddd1f93ebad641a965d2ad1341e1c249f2a0aa789ca8bf4ac558299222c0"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  uses_from_macos "curl"

  on_linux do
    depends_on "libgit2" # for `nu_plugin_gstat`
    depends_on "libx11"
    depends_on "libxcb"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["NU_VENDOR_AUTOLOAD_DIR"] = HOMEBREW_PREFIX/"share/nushell/vendor/autoload"

    system "cargo", "install", *std_cargo_args

    buildpath.glob("crates/nu_plugin_*").each do |plugindir|
      next unless (plugindir/"Cargo.toml").exist?

      system "cargo", "install", *std_cargo_args(path: plugindir)
    end
  end

  test do
    assert_match "homebrew_test",
      pipe_output("#{bin}/nu -c '{ foo: 1, bar: homebrew_test} | get bar'", nil)
  end
end
