class Algernon < Formula
  desc "Pure Go web server with Lua, Markdown, HTTP/2 and template support"
  homepage "https://algernon.roboticoverlords.org"
  url "https://github.com/xyproto/algernon/archive/refs/tags/v1.19.1.tar.gz"
  sha256 "f4f964841a3f94680438f58324bb7cbd8f4f861be93fb45f1bd48b4b978dc10e"
  license "BSD-3-Clause"
  version_scheme 1
  head "https://github.com/xyproto/algernon.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "7726457b50116961ad1fce45308362f5e2cf7bb8633786996dc9f9660fcfadd5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "14ce248ffa568c6cec783b65084941055db725247e0aa6efbc993812e86f591d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "14ce248ffa568c6cec783b65084941055db725247e0aa6efbc993812e86f591d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "14ce248ffa568c6cec783b65084941055db725247e0aa6efbc993812e86f591d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9361a2c6143801c1822cccee53621130caf4591d4d77352e247c47d27b49bddc"
    sha256 cellar: :any,                 x86_64_linux:      "d7ceb1127d80d60776ffd1c7ae8caf7e21a9c7f35dc398edafbd06e3daee40ee"
  end

  depends_on "go" => :build

  # `test do` block runs a local HTTP server
  allow_network_access! :test

  def install
    system "go", "build", *std_go_args, "-mod=vendor"

    bin.install "desktop/mdview"
  end

  test do
    port = free_port
    with_test_process(bin/"algernon", "-s", "-q", "--httponly", "--boltdb", "tmp.db", "--addr", ":#{port}",
                      signal: "HUP") do
      sleep 20
      output = shell_output("curl -sIm3 -o- http://localhost:#{port}")
      assert_match(/200 OK.*Server: Algernon/m, output)
    end
  end
end
