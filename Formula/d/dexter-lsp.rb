class DexterLsp < Formula
  desc "Elixir LSP optimized for large codebases"
  homepage "https://github.com/remoteoss/dexter"
  url "https://github.com/remoteoss/dexter/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "d9bff8a092cd70847a42c79e1e8120be19e3ea26112b2d7cb0656a7320714bb9"
  license "MIT"
  head "https://github.com/remoteoss/dexter.git", branch: "main"

  bottle do
    manifest_sha256 "5f57957a5e2a26e4e15491779410093fcbd877dde4c66d0458fa701a99061b61"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b0988a3ad34d7438bea5913473524456eabe1e8a1ad418f9ba1dc9feb0cc4203"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7357e83de2afa8184fb7308988e3b740f148cf973df2f6a0a447ee60f2d01d57"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "574b9451aa7a318e3750d531eeb793ed5ddb48b576f479d5418c465d55a88ec4"
    sha256 cellar: :any,                 arm64_linux:       "3c2bb9ff71ed6d0ce14db55ef3cc1713722058ffb698165386524e3f88ca31f3"
    sha256 cellar: :any,                 x86_64_linux:      "b928db3ce4e4b6c964c932eec708859ed990cd2e7b40b6e4eea6c10d142531a2"
  end

  depends_on "go" => :build

  uses_from_macos "sqlite" => :build

  conflicts_with "dexter", because: "both install `dexter` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?
    system "go", "build", "-buildvcs=false", *std_go_args(output: bin/"dexter"), "./cmd"

    generate_completions_from_executable(bin/"dexter", "completion")
  end

  test do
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

    Open3.popen3(bin/"dexter", "lsp") do |stdin, stdout|
      stdin.write "Content-Length: #{json.size}\r\n\r\n#{json}"
      assert_match(/^Content-Length: \d+/i, stdout.readline)
    end
  end
end
