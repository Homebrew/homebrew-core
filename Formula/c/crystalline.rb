class Crystalline < Formula
  desc "Language Server Protocol implementation for Crystal"
  homepage "https://github.com/elbywan/crystalline"
  url "https://github.com/elbywan/crystalline/archive/refs/tags/v0.22.0.tar.gz"
  sha256 "901981270aa6b93698bf5d4a93b1c02e8fec822065158f3e8882efd3a2d573af"
  license "MIT"

  bottle do
    manifest_sha256 "30e17870e409f068505b723982bc0279253e7af90a8ad62f2010142037d7b758"
    sha256 arm64_golden_gate: "fc26389c1f93369aa442553d9f5d45cdcc0194895960df336dbe16312a11c768"
    sha256 arm64_tahoe:       "11cbbdd12e910763127926275ac9668320d438cc3350f335007e52ef49c5ee53"
    sha256 arm64_sequoia:     "5d51091f7217d0b50d52d5d02475361651bec54a6ebc77c49a97feeef7e48fef"
    sha256 arm64_linux:       "84efa970f3537458dd4178bd44edf5d10c69dc12b0e1738bc6f42733d3c2abe3"
    sha256 x86_64_linux:      "123420b9b341c010be8a4deaf6a86ab6b931e73cc182798bafb15a14430830c1"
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
