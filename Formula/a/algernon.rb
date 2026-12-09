class Algernon < Formula
  desc "Pure Go web server with Lua, Markdown, HTTP/2 and template support"
  homepage "https://algernon.roboticoverlords.org"
  url "https://github.com/xyproto/algernon/archive/refs/tags/v1.19.2.tar.gz"
  sha256 "484ab91b7fcbff4b6ea24e1e9ce013270937481965f80fc7b5897291b3e9316c"
  license "BSD-3-Clause"
  version_scheme 1
  head "https://github.com/xyproto/algernon.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "0b5272911d8540a56a22f66b89c37ebf5d261e1ddb8666394e2fce420d4048c5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3506d1c79873b8cdf42fbb2c052693de2393322d24fbe8ae13053c1e02cc943d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3506d1c79873b8cdf42fbb2c052693de2393322d24fbe8ae13053c1e02cc943d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3506d1c79873b8cdf42fbb2c052693de2393322d24fbe8ae13053c1e02cc943d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "25486de8a47789eb133cfd5ad9d192923e3fc8be6aa901af479539dccdb8f224"
    sha256 cellar: :any,                 x86_64_linux:      "c4ea67398c9756ffdec136f5a9e6624a757ace58b38a1a7002ab7a485d686cb6"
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
