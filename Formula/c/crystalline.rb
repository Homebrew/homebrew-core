class Crystalline < Formula
  desc "Language Server Protocol implementation for Crystal"
  homepage "https://github.com/elbywan/crystalline"
  url "https://github.com/elbywan/crystalline/archive/refs/tags/v0.20.1.tar.gz"
  sha256 "3c33d1008663510e35bf249ab54cf410ce47b10c1d33a2c99f9fc5d9f99a3629"
  license "MIT"

  bottle do
    rebuild 2
    manifest_sha256 "f45f7e8f1ff88a8909f9f1d0d2df594c01ec7219d221953e9a57d8d82aed8e42"
    sha256 arm64_golden_gate: "2a05e827574f07ab283178ee6688db5bdd79de5d58f1a6491f9b1c7e6d81fa2e"
    sha256 arm64_tahoe:       "dc548f85712528c310d4ec001c4daf2d34cdbce4be2d7699c7ae7b5483d76513"
    sha256 arm64_sequoia:     "45d7719e6fc29a1724970f36bfb7bddddd00d6294420b64eec9bbfad7c16c015"
    sha256 arm64_linux:       "deb03d0e5761d4e6714e403223bfb5171799fe1c18664b06f66945c6753f85d6"
    sha256 x86_64_linux:      "1896197fe1204605c8d28c2774c5178a2b18ebcb9f4df8d1e75fc9317a258c08"
  end

  depends_on "bdw-gc"
  depends_on "crystal"
  depends_on "libyaml"
  depends_on "llvm"
  depends_on "pcre2"

  deny_network_access!

  def fetch
    system "shards", "install", "--production", "--skip-postinstall"
  end

  def install
    system "crystal", "build", "./src/crystalline.cr",
      "--release", "--no-debug",
      "-Dpreview_mt",
      "--progress", "--stats", "--time",
      "-o", "crystalline"

    bin.install "crystalline"
  end

  test do
    payload = <<~JSON
      {
        "jsonrpc": "2.0",
        "id": 1,
        "method": "initialize",
        "params": {
          "processId": 88075,
          "rootUri": null,
          "capabilities": {},
          "trace": "verbose",
          "workspaceFolders": null
        }
      }
    JSON

    request = <<~LSP_REQUEST
      Content-Length: #{payload.size}

      #{payload}
    LSP_REQUEST

    output = pipe_output(bin/"crystalline", request, 0)
    assert_match "Content-Length", output
  end
end
