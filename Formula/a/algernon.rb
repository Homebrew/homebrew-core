class Algernon < Formula
  desc "Pure Go web server with Lua, Markdown, HTTP/2 and template support"
  homepage "https://algernon.roboticoverlords.org"
  url "https://github.com/xyproto/algernon/archive/refs/tags/v1.19.0.tar.gz"
  sha256 "5af060334aff950ee15589ad17fd2521d962efdee8308806cc9f8d9af20188c7"
  license "BSD-3-Clause"
  version_scheme 1
  head "https://github.com/xyproto/algernon.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "2aca46952129ef86faa25187f6f008c7cd07fa57d5f4518cd10d57a4b16522f2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7008f77722ef552dacf68340950965efb3cedaa8e1e7847e2dc1e053404d871c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7008f77722ef552dacf68340950965efb3cedaa8e1e7847e2dc1e053404d871c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7008f77722ef552dacf68340950965efb3cedaa8e1e7847e2dc1e053404d871c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "523f4d68d29fac2049e0e1e69a3d7e1230e7a02fea036bc5d9a677e0271878ef"
    sha256 cellar: :any,                 x86_64_linux:      "2f990cd2b71a7897900cc644cf12e74419bd15c11ee4cbefc8053d3f58134e0b"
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
