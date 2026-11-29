class Gpk < Formula
  desc "TUI and CLI that unifies every package manager on the system"
  homepage "https://github.com/neur0map/glazepkg"
  url "https://github.com/neur0map/glazepkg/archive/refs/tags/v0.7.1.tar.gz"
  sha256 "41ecc9a6de8aece57bd89dfe0692d169458b64e08509890edc279d54a99d2574"
  license "GPL-3.0-or-later"
  head "https://github.com/neur0map/glazepkg.git", branch: "main"

  bottle do
    manifest_sha256 "e13ff32d98e104cc8a704e2ef5ea902b8ce97457ba991dd8faff5a747e171a71"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "320f58ecc79cd744b3740ec8b7ecfbb477cd2a408cb0efb02cccb7c75571fb40"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "320f58ecc79cd744b3740ec8b7ecfbb477cd2a408cb0efb02cccb7c75571fb40"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "320f58ecc79cd744b3740ec8b7ecfbb477cd2a408cb0efb02cccb7c75571fb40"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2b020fa99b79bffcac2583ab98b0046d2c824f42d0d940b4706e7a4593be5113"
    sha256 cellar: :any,                 x86_64_linux:      "dfa51a0cbfdabc6df9e6006a27705d78aa78d07b62c754600f3efc914f831a62"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=v#{version}", tags: "noselfupdate"), "./cmd/gpk"
    generate_completions_from_executable(bin/"gpk", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gpk --version")

    # gpk must enumerate the real Homebrew installation it was just installed into.
    listed = JSON.parse(shell_output("#{bin}/gpk list --json --manager brew --quiet"))
    assert_equal 1, listed["schema"]
    assert listed["data"].any? { |pkg| pkg["name"] == "gpk" }, "gpk did not find itself via brew"

    # gpk must recognise the Homebrew keg that owns its binary rather than self-updating.
    assert_match "brew upgrade gpk", shell_output("#{bin}/gpk update 2>&1", 1)
  end
end
