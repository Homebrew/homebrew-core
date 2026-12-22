class Tombi < Formula
  desc "TOML formatter, linter and language server"
  homepage "https://github.com/tombi-toml/tombi"
  url "https://github.com/tombi-toml/tombi/archive/refs/tags/v1.12.2.tar.gz"
  sha256 "97ef5aad05f356c1317c29ab47e2c74fb2c4dc0088d12f3104f9e3565bd79a43"
  license "MIT"
  head "https://github.com/tombi-toml/tombi.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "cfd041e49b1181cce58cb4044e88f15e7dccf32aba54c093ae106df621fbe267"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "25148e70809f312a960ae4ecb42bb28799e112a8af430983c3577f56b580e736"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "157ccdb5fb8940a775ead9e471f4aea1d8bf8b8cc9c7f9c1f7a20dd505327bc0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c71c792d2e5f70cf5be323e95420e80d367beb09fe881f87633e3ebdba1874c1"
    sha256 cellar: :any,                 arm64_linux:       "5ca8d6c8038e1d551332e2a890a416b3e1dc0c90bfd301703e9384bd783486d4"
    sha256 cellar: :any,                 x86_64_linux:      "4d252a1371002dc54f4730bd423c7cbf424b3a1ccc3f2b27403a7b2eefbfb549"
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
