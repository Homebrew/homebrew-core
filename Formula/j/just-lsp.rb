class JustLsp < Formula
  desc "Language server for just"
  homepage "https://github.com/terror/just-lsp"
  url "https://github.com/terror/just-lsp/archive/refs/tags/0.13.1.tar.gz"
  sha256 "8666a14a2b382c64e4fac9fe1d7cf4338fc456b2ce28194efea423f454572e2a"
  license "CC0-1.0"
  head "https://github.com/terror/just-lsp.git", branch: "master"

  bottle do
    manifest_sha256 "a02e5e863cd2fc0d11f35f0076b52c59ed5f4e3581b5a5e161fcdb325df55f66"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "184320c9dfbe37f55e0d389acc0796539571be9ed04585530c55c7b087a48970"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ebf5693e8db715bca5f6507fc85fe11969bcf8d15b9cbc0435b34cb06d20c8de"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "83a28fb780eab3e024dafb0b00113ad96616a90082506c27555e2701367b1645"
    sha256 cellar: :any,                 arm64_linux:       "4588f98ea99f3c480ee62b4848ecc748c1d73e286ba483be6263a23b51ad7174"
    sha256 cellar: :any,                 x86_64_linux:      "846d29eed3fb44e19d6a59540626ccfa4b901c473251b7a5f0007a11fc64629e"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/just-lsp --version")

    require "open3"

    json = <<~JSON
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

    Open3.popen3(bin/"just-lsp") do |stdin, stdout|
      stdin.write "Content-Length: #{json.size}\r\n\r\n#{json}"
      assert_match(/^Content-Length: \d+/i, stdout.readline)
    end
  end
end
