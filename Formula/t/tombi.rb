class Tombi < Formula
  desc "TOML formatter, linter and language server"
  homepage "https://github.com/tombi-toml/tombi"
  url "https://github.com/tombi-toml/tombi/archive/refs/tags/v1.12.4.tar.gz"
  sha256 "03bcbf1c304a0578426da4353774a31c6b6002e07175df61f042cda69d7d7fcc"
  license "MIT"
  head "https://github.com/tombi-toml/tombi.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "bfb916a9063b15a538c91c3eb145ebfee8ebb3353a8cc88be40363957078e89b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "32f03074562ae23c81c104414b05da2f176f756ecc1a2980dd724b27372d1e79"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "65002311170281e79fa3419067ee91cb9623a7e8c3b6b8bd094471942412be58"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "532a45cf851271c5316eb8574fcec9cff9c7bb2650e37098dab7ccb4c89b95d0"
    sha256 cellar: :any,                 arm64_linux:       "9efc328da23d6d59dcd6c0c24b4d240840fdd632f5fa1d0761f92359e5252d24"
    sha256 cellar: :any,                 x86_64_linux:      "0be50355fe891ebb0cf6389a039ae6b18ec8aee92fd082b9272038da24881a06"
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
