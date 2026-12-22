class Muffet < Formula
  desc "Fast website link checker in Go"
  homepage "https://github.com/raviqqe/muffet"
  url "https://github.com/raviqqe/muffet/archive/refs/tags/v2.11.14.tar.gz"
  sha256 "395722cbf47d70fd56f99ba83dae6ce34c6e02a0e1dbd378db6372a94686e8ec"
  license "MIT"
  head "https://github.com/raviqqe/muffet.git", branch: "main"

  bottle do
    manifest_sha256 "e8cca499b82fa37c74f83bc3fa7eb389dce79c1ec78063294a120875f08feb01"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b662ddb31fbb9957a4676f38a5d9e2cd4b7b5abedf9919b897f2f2b134046d30"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b662ddb31fbb9957a4676f38a5d9e2cd4b7b5abedf9919b897f2f2b134046d30"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b662ddb31fbb9957a4676f38a5d9e2cd4b7b5abedf9919b897f2f2b134046d30"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3a81c745f301496164d38099c62b155ff9edc7088639e87d3aaad6caa0e1ecd1"
    sha256 cellar: :any,                 x86_64_linux:      "cb7e9b390dc423ee47226520a49031aecf05dc6c99aa41176f128f6f2cc617a8"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/muffet --version")

    expected = "failed to fetch root page: lookup does.not.exist"
    assert_match expected, shell_output("#{bin}/muffet https://does.not.exist 2>&1", 1)
  end
end
