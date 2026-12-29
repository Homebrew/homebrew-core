class XCmd < Formula
  desc "Bootstrap 1000+ command-line tools in seconds"
  homepage "https://x-cmd.com"
  url "https://github.com/x-cmd/x-cmd/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "90f4160c07d938eff5c491d5453d10bc02148ef36186a1400f39ba1b3a725324"
  license all_of: ["Apache-2.0", "MIT", "BSD-3-Clause"]
  head "https://github.com/x-cmd/x-cmd.git", branch: "X"

  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "f02fce7d2d207b59fc6ec61a95cd2170538b233a235b6388ac67c0ca06a2ff2b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a6fd3ba5ee7824f294de186bb31246686c7ac6009b3b75eb61c3e7be20381515"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a6fd3ba5ee7824f294de186bb31246686c7ac6009b3b75eb61c3e7be20381515"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a6fd3ba5ee7824f294de186bb31246686c7ac6009b3b75eb61c3e7be20381515"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e3fe69f6681173f8c18c69c97d06f66dfcc5426bf104bbdbdd6ec987e7cf84b4"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e3fe69f6681173f8c18c69c97d06f66dfcc5426bf104bbdbdd6ec987e7cf84b4"
  end

  deny_network_access!

  def install
    # Build an `:all` bottle
    inreplace %w[mod/brew/lib/snap mod/mac/lib/sb/lib.sb mod/x-cmd/lib/bin/x], "/opt/homebrew", HOMEBREW_PREFIX

    prefix.install Dir.glob("*")
    prefix.install Dir.glob(".x-cmd")
    inreplace prefix/"mod/x-cmd/lib/bin/x-cmd", "/opt/homebrew/Cellar/x-cmd/latest", prefix.to_s
    bin.install prefix/"mod/x-cmd/lib/bin/x-cmd"
  end

  test do
    assert_match "Welcome to x-cmd", shell_output("#{bin}/x-cmd 2>&1")
    assert_match "hello", shell_output("#{bin}/x-cmd cowsay hello")
  end
end
