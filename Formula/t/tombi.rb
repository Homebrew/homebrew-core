class Tombi < Formula
  desc "TOML formatter, linter and language server"
  homepage "https://github.com/tombi-toml/tombi"
  url "https://github.com/tombi-toml/tombi/archive/refs/tags/v1.11.4.tar.gz"
  sha256 "f4eb56a3c9578ecd854cdfe71e3f5ab0551f2d1f40a9cac173e0b080ec244688"
  license "MIT"
  head "https://github.com/tombi-toml/tombi.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "2fd84df6acaa73b649865cb3436ae63f4043a73078b70d5d05ea5a70fa8e3e2d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1b18da40b4ea739bff5a95b12e3ca2366213383c1ea574a873f03464d6f6a6e1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "921f3e84fb1f9df198f856a989d953e92f0a13142e2f272fa49c502d4c914a59"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7b01589cf3c219a61360c408d17cb497d0c419ae514dc92446f4ab7d484d0c42"
    sha256 cellar: :any,                 arm64_linux:       "efb45e8634625e87d0f3141d282cae22a94d26a11858dd1282cd324f53fccaaa"
    sha256 cellar: :any,                 x86_64_linux:      "e1d6f9b3735cc0cf373647b957e3dd1bd4ca9bbd59ec633dfdc0f9411f01a35e"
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
