class DexterLsp < Formula
  desc "Elixir LSP optimized for large codebases"
  homepage "https://github.com/remoteoss/dexter"
  url "https://github.com/remoteoss/dexter/archive/refs/tags/v0.8.1.tar.gz"
  sha256 "cf88eed71b1dc411941ddcfac9c9323e1730d806030be7e851a4b7eb37e3de18"
  license "MIT"
  head "https://github.com/remoteoss/dexter.git", branch: "main"

  bottle do
    manifest_sha256 "418d1bacc6257dffe49b9f23b40f85134b76534ad5468d2568033afdfaebeaeb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f1cec10657c8951a3ae5973f7bccc82a432b06275ecc60b72bc085ed9646d6d7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "87394c3f614331e95d2281055ea0671ac9200cf67f934b321416c1fc22338992"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "05a33105d26cfd3d9a6d7b066bff2fe9644e18b0831b8b03073e4a6aa740d096"
    sha256 cellar: :any,                 arm64_linux:       "f38fb8c8f699581e0feeefa4e525008ac96ca68be513e310dd590a33910ddbb8"
    sha256 cellar: :any,                 x86_64_linux:      "747765d43fab0a7a0600d988c0abc9fbd3d4b838ff1bfc411db70913814aa5c0"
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
