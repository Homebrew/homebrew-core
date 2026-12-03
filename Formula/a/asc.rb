class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.11.0.tar.gz"
  sha256 "7b70560e5262a66c4cdf0624d501799eccdbbd6ed742fecf380f772b29af4b7a"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "52165e16b7b79f4767cfae60fa2745885d55998d4d18ded9d82c096d27aa4c2a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b8814d0947043d7fbddfe9b33ca42abcbf79f4d3f89f7d79133bd87841daf7a9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8e8a27c4f3d4a46927a63dc1a9ee6646e2e923dbd775b6a65c4841a7f6cb6938"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7df662879e34cd5d1fcb9dd4a3804bb81cf451151a01f29f9c64a1f43cf6b1da"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5c89ff41dd88449cca6939509125422e1e3c577aab94d324ffe1394db4d3c3c3"
    sha256 cellar: :any,                 x86_64_linux:      "d80caa4db029cff04be0ba0b9f2de46fecead0a1dfdaddd3b980a7643d047599"
  end

  depends_on "go" => :build

  conflicts_with "asccli", because: "both install `asc` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"asc", "completion", "--shell")
  end

  test do
    system bin/"asc", "init", "--path", testpath/"ASC.md", "--link=false"
    assert_path_exists testpath/"ASC.md"
    assert_match "asc cli reference", (testpath/"ASC.md").read
    assert_match version.to_s, shell_output("#{bin}/asc version")
  end
end
