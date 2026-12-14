class Spicedb < Formula
  desc "Open Source, Google Zanzibar-inspired database"
  homepage "https://authzed.com/docs/spicedb/getting-started/discovering-spicedb"
  url "https://github.com/authzed/spicedb/archive/refs/tags/v1.57.2.tar.gz"
  sha256 "2ef6f888c368a0d813477b16a6be3c60a6928ec19e981e703f32f517522e0262"
  license "Apache-2.0"
  head "https://github.com/authzed/spicedb.git", branch: "main"

  bottle do
    manifest_sha256 "7fda264cfae94228df35719994b4844ab971d8eae5ec44765f8b53f93328a0b7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b24a08f1beebd3995d29d6c00c3dd47738e2d9a303c3bdb5d07cbb994b7bce3f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6103fe60435c68de3884a929746fd83b4cbb4c104b578a071eda1ccd86e00b3e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7d87ab2d465b131e94f56299e7d0d4a6d80f72cf2accd3099153bac25f4b559a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2aff36836632a0e0537503d67ee901637cdef6bc0b5184dce642d7d0a0f5f24a"
    sha256 cellar: :any,                 x86_64_linux:      "7274ff57506c1c0b5f0478cb1b6bec7f7fd64e3011f3bfc3941fa4c9e85b96c8"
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
