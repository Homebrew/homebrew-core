class Tombi < Formula
  desc "TOML formatter, linter and language server"
  homepage "https://github.com/tombi-toml/tombi"
  url "https://github.com/tombi-toml/tombi/archive/refs/tags/v1.12.9.tar.gz"
  sha256 "9ff75ed442efad9a9429a4751cd9886633e200d3db864036fb2148d86f26274b"
  license "MIT"
  head "https://github.com/tombi-toml/tombi.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "88f1b153f52da398ec018eeaf0057db0dc11ea889c55ef6faec369ea8525e7fc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "423d5a729f6c258d350b754953a0707df29e6faff3f2d398c413946565c0a022"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bfdbe5fa93761050300b64c396f03225a181484094861f8a31d1099251819f2f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e1f21721e772517d20b86c6d9ff00e35971c1488d5b70c240131581901f25689"
    sha256 cellar: :any,                 arm64_linux:       "8a945a90801add11948b4599f38940a180205455c95e1cccac0e27efe01875ea"
    sha256 cellar: :any,                 x86_64_linux:      "f2db0774d0466274ef92ee828af59f947ef82e19d8c1945e545607ab00334b83"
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
