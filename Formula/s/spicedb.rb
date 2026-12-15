class Spicedb < Formula
  desc "Open Source, Google Zanzibar-inspired database"
  homepage "https://authzed.com/docs/spicedb/getting-started/discovering-spicedb"
  url "https://github.com/authzed/spicedb/archive/refs/tags/v1.58.0.tar.gz"
  sha256 "587301c4d30b0c2892307b14b22a7465481864188e87f02a95d9728f4f4712a3"
  license "Apache-2.0"
  head "https://github.com/authzed/spicedb.git", branch: "main"

  bottle do
    manifest_sha256 "0d1436a8e49bc148d57cf235ae0ece6d2bef23cc2e3fa37dd12630912d49ad30"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "40e290cb0f7637ff4ee3d1a5e69ad960cb66bcea543842550675634c60ba40b6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1df5df69ce2493eace7abff8befa1901e16bf24445e773ed8f235ed321af9bbc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2e981c4c62804bd6a96e4be169dad3eb8bc15ab7ef4950f4ab4fe2bd66c5864d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "47c69913b61042d759c16c97b24220b5f6b981e583d27021f54e9de41295a6ea"
    sha256 cellar: :any,                 x86_64_linux:      "f19636ce92e845dc6cb8c81884a5b1bc057481fec1a19d459bdbd3113ccd11d0"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/jzelinskie/cobrautil/v2.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/spicedb"

    generate_completions_from_executable(bin/"spicedb", shell_parameter_format: :cobra)
    (man1/"spicedb.1").write Utils.safe_popen_read(bin/"spicedb", "man")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/spicedb version")

    require "open3"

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

    Open3.popen3(bin/"spicedb", "lsp") do |stdin, stdout|
      stdin.write "Content-Length: #{json.size}\r\n\r\n#{json}"
      assert_match(/^Content-Length: \d+/i, stdout.readline)
    end
  end
end
