class Algernon < Formula
  desc "Pure Go web server with Lua, Markdown, HTTP/2 and template support"
  homepage "https://algernon.roboticoverlords.org"
  url "https://github.com/xyproto/algernon/archive/refs/tags/v1.18.1.tar.gz"
  sha256 "50e45432100774d2d039760dcea692c31ec327cde42650a1b50a59c890f8ed25"
  license "BSD-3-Clause"
  version_scheme 1
  head "https://github.com/xyproto/algernon.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b5a957cd4397d09f50ebca5bf70fcf8cff77e0de34f850fe27526cc64a697668"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6763710b34f4e8a268abc6087be67a0fa440c1415835747c8241683c260358a9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6763710b34f4e8a268abc6087be67a0fa440c1415835747c8241683c260358a9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6763710b34f4e8a268abc6087be67a0fa440c1415835747c8241683c260358a9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "daeb336633c8a38453cba4314356f911ef1ca33b09ef9d6b5cb11f85b1705090"
    sha256 cellar: :any,                 x86_64_linux:      "49416271e95f4b12ff3deeaac64cf87b0ac1eaeaf435c2b24a9febe36a0a0ce6"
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
