class Purr < Formula
  desc "Versatile zsh CLI tool for viewing and searching through Android logcat output"
  homepage "https://github.com/google/purr"
  url "https://github.com/google/purr/archive/refs/tags/v3.0.0.tar.gz"
  sha256 "ef6419209cffde466925cc8610a07a473460b99e8bba59e7d11a6bc21c26449e"
  license "Apache-2.0"
  head "https://github.com/google/purr.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "19ee37a36a7aef69d23abe338f5b02750e0b9b5286cbf1dca4121472d553f28b"
    sha256 cellar: :any_skip_relocation, all: "8b49680bea9c23c42497fb937f830479971b2c5aa6a7d1fb4ba14b7a83da6baf"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  def caveats
    <<~EOS
      At runtime, adb must be accessible from your PATH.

      You can install adb from Homebrew Cask:
        brew install --cask android-platform-tools
    EOS
  end

  test do
    # purr is a TUI application
    assert_match version.to_s, shell_output("#{bin}/purr -v")
  end
end
