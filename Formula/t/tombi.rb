class Tombi < Formula
  desc "TOML formatter, linter and language server"
  homepage "https://github.com/tombi-toml/tombi"
  url "https://github.com/tombi-toml/tombi/archive/refs/tags/v1.12.10.tar.gz"
  sha256 "bb3ed319a2cea950ac4f8c0182c5ff6347674d3c09f7d9cc4a3e901a61d4d05b"
  license "MIT"
  head "https://github.com/tombi-toml/tombi.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "7a6a0554c4ca96a79c388733964d51b0894a575002cc033145f6b185120a8d21"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fbab52d2a036cd0b37979c4eae365f889506788d65f6ca33e4e2db7cce5c8835"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f6bf886000f7b522dd1b965310382ff14db6ddfc22e850526d3569e5b78df7b1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "03d4954065cc4980a59a8db44cd27313109fdc95797507d1329786807a9003ed"
    sha256 cellar: :any,                 arm64_linux:       "e7ace3a4962b6e90a2c8f6e7adc1ac64e9080c48c5ce289ea4c534c9bfd36490"
    sha256 cellar: :any,                 x86_64_linux:      "abb6229e75e22db7c3916d768d824083ca8f25d4c9f73688033555e1b409a5d4"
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
