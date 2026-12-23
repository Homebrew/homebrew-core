class Tombi < Formula
  desc "TOML formatter, linter and language server"
  homepage "https://github.com/tombi-toml/tombi"
  url "https://github.com/tombi-toml/tombi/archive/refs/tags/v1.12.3.tar.gz"
  sha256 "7d301d3fd9a39b806a88f2b96100a0899935ef68126595c3b3f42538e3c5ceac"
  license "MIT"
  head "https://github.com/tombi-toml/tombi.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "74ab312059750a4a9b05d2c5e88a6ed65ffde16a6194830a3815d197a47a59b7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "451dae54825aadbc200fbc8d2f5592f5ca613760cbec12d8f3b138d5d4eb508b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "03d337b30d0de69ce8e9b581b3f1ea6aeb68c9fe344e0480e5f9e01e5b25e0d7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2d4bc271b98699308a989d9d9ddcb10e6b8c27311bd2babf370b258265ba98da"
    sha256 cellar: :any,                 arm64_linux:       "deafafd540d3b943632ae1e975c0030ea50243fc3ca4b616e920804523a06ccc"
    sha256 cellar: :any,                 x86_64_linux:      "3ce6c236e2d5167d5bf4d403581337afdf927822012d797e4950208bab8841cb"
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
