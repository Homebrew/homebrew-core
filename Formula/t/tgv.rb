class Tgv < Formula
  desc "Terminal genome browser with vim-like motions"
  homepage "https://github.com/zeqianli/tgv"
  url "https://github.com/zeqianli/tgv/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "a8dc344236c70b9ee301a429eae9b3cc16650753c08713bb2d8a49198a6d36c6"
  license "MIT"
  head "https://github.com/zeqianli/tgv.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "43cdaaadfe900c09593d44415cccfa486564f0d01c8a3ece67b0ffd579649dce"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fbeefe70d7a830e20e95b9992a6575f3c7078ab74943923c6f2155b5f7e65daf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d615cd7f71febf4fb52e90d2b835c02c069f5ab255abb65a98e1b7cd3a1fc644"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "97f1571f505f069d0f3d0bb9743d74ef7c621ac3385b84a2f319d47439584989"
    sha256 cellar: :any,                 arm64_linux:       "fb57d677cee270028465302d2276cd780fa1b3bb84b6cf09bf3c84f402ebf11c"
    sha256 cellar: :any,                 x86_64_linux:      "ceb1a86cc29b4d99437906ae8a7b68c9f290ced890b7fc297b6a85ab8877472b"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/tgv")
  end

  test do
    ENV["HOME"] = testpath
    assert_match version.to_s, shell_output("#{bin}/tgv --version")
    assert_match "celegans (UCSC assembly: ce11)", shell_output("#{bin}/tgv list")

    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"brew","version":"1"}}}
    JSON
    output = pipe_output("#{bin}/tgv mcp", json, 0)
    assert_match "\"serverInfo\":{\"name\":\"tgv\",\"version\":\"#{version}\"}", output
  end
end
