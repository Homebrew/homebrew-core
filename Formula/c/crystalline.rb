class Crystalline < Formula
  desc "Language Server Protocol implementation for Crystal"
  homepage "https://github.com/elbywan/crystalline"
  url "https://github.com/elbywan/crystalline/archive/refs/tags/v0.20.1.tar.gz"
  sha256 "3c33d1008663510e35bf249ab54cf410ce47b10c1d33a2c99f9fc5d9f99a3629"
  license "MIT"

  bottle do
    manifest_sha256 "9ffcfa0653ede966fb3fbde78022fa9b7831a4be6566025cd76237be4ba32a6d"
    sha256 arm64_golden_gate: "2066d157243425ccdc0628354e5da686a5fa195705996f0be2eb5e65398955f7"
    sha256 arm64_tahoe:       "dbc2534560d9c4d772191432c85ffa0e9507e8015e810dfb9be8c57e1e71399c"
    sha256 arm64_sequoia:     "ad3594d969d8baf35c1e62a09496fb7aa78c7c93ad54ee848418cf81a7410e1f"
    sha256 arm64_linux:       "8f86297ee44a75509ebde18767af60efad27f8fa5b0fdc8d7cca1e8c092d9454"
    sha256 x86_64_linux:      "f69b61b280ca51f6ba50bb00f1ddbdfe67aa0d6b44af12fa695c5996242a6768"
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
