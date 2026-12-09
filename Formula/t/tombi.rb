class Tombi < Formula
  desc "TOML formatter, linter and language server"
  homepage "https://github.com/tombi-toml/tombi"
  url "https://github.com/tombi-toml/tombi/archive/refs/tags/v1.12.0.tar.gz"
  sha256 "01f3f94be00b4643fa2fa777da8b414424174c8ec2904dfca3aa7d4179a5ef1b"
  license "MIT"
  head "https://github.com/tombi-toml/tombi.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "fd04442a3b1eafd2f9f30864170d1e417faa0b569ac3105017761344c68b9bfa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8709b3357b52871b41f8c95c1620d0a4e84fa113b577b60c4686432b55fe5831"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "aa882b979d599e23467fdfe0d5cc19a88aa1b6ec8cb9f7838015177672d40ef1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "725c36fde83f4794c489b827aa29a8f28395809f11f208c6994466221849bf6f"
    sha256 cellar: :any,                 arm64_linux:       "bbf7866350422d10f514bb30f4b6517e135dbab319d9bd9bb5159249b94d456a"
    sha256 cellar: :any,                 x86_64_linux:      "d5f273cc94c73c04e4f6d2d1242ec9177015ce49187f4e311a247d0488b7018d"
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
