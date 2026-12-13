class Rogcat < Formula
  desc "Adb logcat wrapper"
  homepage "https://github.com/flxo/rogcat"
  url "https://github.com/flxo/rogcat/archive/refs/tags/v0.5.1.tar.gz"
  sha256 "39fcc386212d0f4c37bbb838e8c51503706e298e4e27b4ac20b974554ebf30b2"
  license "MIT"

  bottle do
    manifest_sha256 "2fd88d521a133664ef2461735307bcd7f7a9042b80f23f58314af3453139e585"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "be2b39dc2d58ed7db154dd7abc8257e6faec90537315ad4b3a8383690d3df92e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8a35b5acd28642f33e73b22f6a83ce1f3679f59bdb0798b9203f2995d73be318"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0ec3e7d75531899ee6fec240db566acad997b1c9b765d02cc57fb83e3c70aadc"
    sha256 cellar: :any,                 arm64_linux:       "d3fe4e336b0bf6d80b4de10c61670267a58f5686fdb3c5f7797176c7851e2dae"
    sha256 cellar: :any,                 x86_64_linux:      "9e990e3ed90d8d9d399e995ae970cfacbe9518395e5e11db5fa02c97869e5208"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "bzip2"

  on_linux do
    depends_on "systemd" # for libudev
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"rogcat", "completions")
  end

  def caveats
    <<~EOS
      At runtime, adb must be accessible from your PATH.

      You can install adb from Homebrew Cask:
        brew install --cask android-platform-tools
    EOS
  end

  test do
    output = shell_output("#{bin}/rogcat devices 2>&1", 101)
    assert_match "Failed to find adb", output

    assert_match version.to_s, shell_output("#{bin}/rogcat --version")
  end
end
