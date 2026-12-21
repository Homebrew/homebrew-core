class Algernon < Formula
  desc "Pure Go web server with Lua, Markdown, HTTP/2 and template support"
  homepage "https://algernon.roboticoverlords.org"
  url "https://github.com/xyproto/algernon/archive/refs/tags/v1.19.3.tar.gz"
  sha256 "5859819ebb93972bbe43dc38f6bafb9e001080a4126669ec49f410e93476be5a"
  license "BSD-3-Clause"
  version_scheme 1
  head "https://github.com/xyproto/algernon.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "e927f197ce0a821ac04ecfe7837d94629d2cf0f08b50962d5d1a1f9689450132"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c14301d5c525ffea14dfd5c2ef036118aab78c8f7a85f155fdfeb14c4f38e951"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c14301d5c525ffea14dfd5c2ef036118aab78c8f7a85f155fdfeb14c4f38e951"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c14301d5c525ffea14dfd5c2ef036118aab78c8f7a85f155fdfeb14c4f38e951"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8bf3f160bcca4c450683f28552fe5f1ab174d18c46095c532e612bff63748d75"
    sha256 cellar: :any,                 x86_64_linux:      "69267c2b0714497561b7c2354977d6ef92f6051484d666038a59a39b4ee6f335"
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
