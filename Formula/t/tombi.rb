class Tombi < Formula
  desc "TOML formatter, linter and language server"
  homepage "https://github.com/tombi-toml/tombi"
  url "https://github.com/tombi-toml/tombi/archive/refs/tags/v1.12.11.tar.gz"
  sha256 "065f3ca865b6b54a85d7ce1a3839dda6f0640a74c673c6e2bcd59d7ee103bc71"
  license "MIT"
  head "https://github.com/tombi-toml/tombi.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "0a13c0d6fea80cbc20f36689df71de829d7ed8cd3f5872cf75f9eb6f5ca7c9d3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bffc4c2782c899b78dbae42abb2d48ab5039dd3bc644a7914a40f5cc3fe86952"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "99ae08fed30cd8a32dc496d9907369965efb024ef0392f8ccb32510a7bff1f83"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6aabef869c86db4f259498a5a6af5bf2f845b3a7879fb78cd0cc1c899447c795"
    sha256 cellar: :any,                 arm64_linux:       "67dd83eb139d5bfbdbb96a984bcc66fdb63383b1a769be20515cc4b4ba747d3f"
    sha256 cellar: :any,                 x86_64_linux:      "582531ce8c6ee62618016446ece18f0208b4556eb7daafc463523744d8d2222e"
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
