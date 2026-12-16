class Zls < Formula
  desc "Language Server for Zig"
  homepage "https://zigtools.org/zls/"
  url "https://github.com/zigtools/zls/archive/refs/tags/0.17.1.tar.gz"
  sha256 "59dc5e8846b12dfd4da7e768ea29192dad621f30057dd4074e1b1746aedf6066"
  license "MIT"
  head "https://github.com/zigtools/zls.git", branch: "master"

  bottle do
    manifest_sha256 "1acbd5345f1cb190fadcf425d567d4dd99b2e8043c4a3f94967dfd83a364052c"
    sha256 arm64_golden_gate: "4158a76afcbf4b847116ef83153dac87a2879991155949ed1c0bffe48b257e40"
    sha256 arm64_tahoe:       "da14acabf6fa18128294a9e87d1fdf02ffe9b4b3cc1f89e8679fdd5304b3318c"
    sha256 arm64_sequoia:     "bd11321fa09967597b5e8cccaf5cdba8cb84b745003f93f38c050308b36f5394"
    sha256 arm64_linux:       "c44e2fb40e1f42a9f7c6c0cb26bd0ea78e30ef2213fb44f301094c6540d53e24"
    sha256 x86_64_linux:      "466f9b83b3a168eb579f5410b8648e0487721407781d07f33e4bd520ddaa4e5a"
  end

  depends_on "zig"

  deny_network_access!

  def fetch
    system "zig", "build", "--fetch"
  end

  def install
    system "zig", "build", *std_zig_args
  end

  test do
    test_config = testpath/"zls.json"
    test_config.write <<~JSON
      {
        "enable_semantic_tokens": true
      }
    JSON

    json = <<~JSON
      {
        "jsonrpc": "2.0",
        "id": 1,
        "method": "initialize",
        "params": {
          "rootUri": null,
          "capabilities": {}
        }
      }
    JSON

    input = "Content-Length: #{json.size}\r\n\r\n#{json}"
    output = pipe_output("#{bin}/zls --config-path #{test_config}", input, 1)
    assert_match(/^Content-Length: \d+/i, output)

    assert_match version.to_s, shell_output("#{bin}/zls --version")
  end
end
