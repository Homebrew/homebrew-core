class Algernon < Formula
  desc "Pure Go web server with Lua, Markdown, HTTP/2 and template support"
  homepage "https://algernon.roboticoverlords.org"
  url "https://github.com/xyproto/algernon/archive/refs/tags/v1.19.4.tar.gz"
  sha256 "7a64a3e79078b683e4fce227a2710e9748c1c7cd44736bdf5b29f9781c609335"
  license "BSD-3-Clause"
  version_scheme 1
  head "https://github.com/xyproto/algernon.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "f91c93e6d65a42887435cfb21e8427964c0cc7e7a155061103d4c84cdbd5d1b8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3048019a122fbc678905d219f052f492a0448f852f69e795907393e55499faae"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3048019a122fbc678905d219f052f492a0448f852f69e795907393e55499faae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3048019a122fbc678905d219f052f492a0448f852f69e795907393e55499faae"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f18d239f63e996d8791cb2503545b9d8f799366f74b2cbd2ff979c3abcb12526"
    sha256 cellar: :any,                 x86_64_linux:      "d35b8134b374d46571b7b7e35154cc8cd4575f30c0f331581f03484f5eabb1b3"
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
