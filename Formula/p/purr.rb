class Purr < Formula
  desc "Versatile zsh CLI tool for viewing and searching through Android logcat output"
  homepage "https://github.com/google/purr"
  url "https://github.com/google/purr/archive/refs/tags/v3.0.0.tar.gz"
  sha256 "ef6419209cffde466925cc8610a07a473460b99e8bba59e7d11a6bc21c26449e"
  license "Apache-2.0"
  head "https://github.com/google/purr.git", branch: "main"

  bottle do
    manifest_sha256 "b76448776a6f75d2d12daea28d33285a679f7558cc023fe1242855e437e11427"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4bf70264ea73f1bf915cc095ea5a1d3fd0a8f56886746eb257c1fa187c8f1e69"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "22b81770107e98fb10d554a54508618c0076b124c097d9753c98cf1ee192bf71"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dd1f95f090b7ba533283ec3d9e734d00fc7a21baf9fe316af23f6eb36da19025"
    sha256 cellar: :any,                 arm64_linux:       "507147df16516bbb591e3559ac68662047dc5c4316eb8337dc838c1bf156b93f"
    sha256 cellar: :any,                 x86_64_linux:      "5f3431d1af718adfc8166bc72a7161495390b9867e6e5d807cdded13b570c8e6"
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
