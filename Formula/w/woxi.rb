class Woxi < Formula
  desc "Interpreter for a subset of the Wolfram Language"
  homepage "https://github.com/ad-si/Woxi"
  url "https://github.com/ad-si/Woxi/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "5cbc325ee5b464208c678da30e81338b1d4b083665cd10c7c5dc22ebad45d9c4"
  license "AGPL-3.0-or-later"
  head "https://github.com/ad-si/Woxi.git", branch: "main"

  bottle do
    manifest_sha256 "3082bdee56e57bb5f473aa0006b79d5d436491c930837c3aebbfd9d9c969e172"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4a70d45006c4e96842a2ee5c303f299d0fbcff5ef8b65b619984a5bf3982a44c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "89f0e8760e36fac2b698dd59ea6624959d38941943333a413f27d3fe2dbd0647"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "649cce1361227091c8cf419126d452b72bf78d62ec553d297e717354ad9d2460"
    sha256 cellar: :any,                 arm64_linux:       "ab462a405c66bcc673b2a8f825a96fb47a8df1c742bb92ae694e0a19a00b8833"
    sha256 cellar: :any,                 x86_64_linux:      "a87aab3aad917b790422347499c901501a5b83e5f7d1f44e48e6478f77793322"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", "--bin", "woxi", *std_cargo_args
  end

  test do
    assert_equal "3", shell_output("#{bin}/woxi eval 'Plus[1, 2]'").strip
    assert_match version.to_s, shell_output("#{bin}/woxi --version")
  end
end
