class Crystalline < Formula
  desc "Language Server Protocol implementation for Crystal"
  homepage "https://github.com/elbywan/crystalline"
  url "https://github.com/elbywan/crystalline/archive/refs/tags/v0.20.0.tar.gz"
  sha256 "8693e91c0f2afa9afa66885aa2bbdc971e539ff95e3d89b2f5d499d07acad02d"
  license "MIT"
  revision 1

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
    # Exit at the end of input instead of retrying forever
    # Remove when crystalline uses an `lsp` shard release with this fix
    inreplace "lib/lsp/src/server.cr" do |s|
      s.gsub! "content_length = uninitialized Int32", "content_length : Int32? = nil"
      s.gsub! "break if (header = io.gets).nil?", "raise IO::EOFError.new if (header = io.gets).nil?"
    end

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
