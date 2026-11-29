class Zot < Formula
  desc "Lightweight coding agent harness written in Go"
  homepage "https://www.zot.sh/"
  url "https://github.com/patriceckhart/zot/archive/refs/tags/v0.4.92.tar.gz"
  sha256 "03dec6404a10d3e5316bfe0ffc8901299d12ce21f0b8d4a5fa1bc8fed00c8407"
  license "MIT"
  head "https://github.com/patriceckhart/zot.git", branch: "main"

  bottle do
    manifest_sha256 "eb26a070af13bf18dbe098bfbf0c66ae30a5f3fdfba2bc6cac5d23f2dc41aa30"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "aa29d1aec92f45a545bb94bf4e0f35eb99562a1fb4a4171032744221c4dc7b9f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "aa29d1aec92f45a545bb94bf4e0f35eb99562a1fb4a4171032744221c4dc7b9f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "aa29d1aec92f45a545bb94bf4e0f35eb99562a1fb4a4171032744221c4dc7b9f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9cdd7f34dd8dadaf2a24cc246b675f9a46653a903ef922417929b8d445cad2ab"
    sha256 cellar: :any,                 x86_64_linux:      "09a4df97ababee4d99ebce854f4514cb15b8906077f70e9350d3f8ee5fe976fc"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/zot"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/zot --version")
    assert_match "zot: no credential for anthropic", shell_output("#{bin}/zot rpc 2>&1", 1)
  end
end
