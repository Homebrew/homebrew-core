class Tombi < Formula
  desc "TOML formatter, linter and language server"
  homepage "https://github.com/tombi-toml/tombi"
  url "https://github.com/tombi-toml/tombi/archive/refs/tags/v1.12.1.tar.gz"
  sha256 "b589683cb55ee7162ac424bcc0f9d1c74084fc9959eca8864d58c33897575312"
  license "MIT"
  head "https://github.com/tombi-toml/tombi.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "d3625483c7b81a08bfb7386e0dce35424c550a62a18f34f6b3f6af0e7bab5e47"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "44787b7d3a64258d776fe6d41a1ca6b8088acf32df60a61ae08a59c9b5037ffc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "444e840a1569e400d5a718afd1e4c40e9581eca60df1ddc25310b27ff4ea32d8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3d4b2aa78ceea34319ec6ef472ed2c1e54043faa52b4a667fc130dde0fd627ce"
    sha256 cellar: :any,                 arm64_linux:       "6725c9ab7db541c65e20d818c91b77601129bc5ffdc041d24a48adc56d033dcc"
    sha256 cellar: :any,                 x86_64_linux:      "1f82578af251d6e47f31a4da8a9db8367c3c7eef4e90fda746f667e3b06d5036"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", "rust/tombi-cli/Cargo.toml"
  end

  def install
    ENV["TOMBI_VERSION"] = version.to_s
    system "cargo", "xtask", "set-version"
    system "cargo", "install", *std_cargo_args(path: "rust/tombi-cli")

    generate_completions_from_executable(bin/"tombi", "completion", shells: [:bash, :zsh, :fish, :pwsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tombi --version")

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

    Open3.popen3(bin/"tombi", "lsp") do |stdin, stdout|
      stdin.write "Content-Length: #{json.size}\r\n\r\n#{json}"
      sleep 1
      assert_match(/^Content-Length: \d+/i, stdout.readline)
    end
  end
end
