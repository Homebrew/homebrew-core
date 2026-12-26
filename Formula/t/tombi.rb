class Tombi < Formula
  desc "TOML formatter, linter and language server"
  homepage "https://github.com/tombi-toml/tombi"
  url "https://github.com/tombi-toml/tombi/archive/refs/tags/v1.12.5.tar.gz"
  sha256 "339f958923e3e30dbe831bc6449f8e1a3d7152a4274d225025700984975ad8ce"
  license "MIT"
  head "https://github.com/tombi-toml/tombi.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "75efc5cd61a530c41c696a54194d434dfbbef3e273dd22047986d11b0426926d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8e486c1b44343a46efdf4a9c281fb7d375bf595f842cf657002d482a52929a2d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ce05dbfdb0898ab912ef1dca69555b4567d51ed68bfc42d3a0d19fff762a2b01"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "030834d031a72e0df1570c438baf1dcc9bfe605a2d564b30e7ad6546d8ce70a6"
    sha256 cellar: :any,                 arm64_linux:       "f55e79258dbdf948b684c494671b77117b375908536ce025d874733aefa95640"
    sha256 cellar: :any,                 x86_64_linux:      "dec521f177f9a083c5f3afba1763eb648b9951d72fb0439fd1f0b1481c7d7502"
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
