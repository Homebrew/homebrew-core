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
    manifest_sha256 "a6e6a425857a5b7975c2c70d5a5e2886724f8777fe2843fc6ea8ae489c7898b0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ec83444ba2e5c7a52884e3b0b8a02e878f6098b3eb03150a1ad1ce2c7c08078d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3e4ad8631fa430bbd6a7012e27e67e9bd8e728640cb42fec00eb93e1f4cabc19"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a3a8db15890a773a712226f4e3d21cc046de8388dfddcee611ba5144cd1b995d"
    sha256 cellar: :any,                 arm64_linux:       "0aafe9466b3bc62c33288ee8f382f6c3b2f82c4e0d687cfd21928a335edb9aa8"
    sha256 cellar: :any,                 x86_64_linux:      "a94492a8baf37d333caffaa8bea539c5f928a48ae9d0fa8ee95e3b7ce40a11bd"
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
