class HelmLs < Formula
  desc "Language server for Helm"
  homepage "https://github.com/mrjosh/helm-ls"
  url "https://github.com/mrjosh/helm-ls/archive/refs/tags/v0.5.5.tar.gz"
  sha256 "014a7118a291ea73d0792e4426b19b3b39d623b75ad50c2bbca588477ffea9da"
  license "MIT"
  head "https://github.com/mrjosh/helm-ls.git", branch: "master"

  bottle do
    manifest_sha256 "5f73614d369815a948db1e9a987ad48dc7ee15ca0f471bf9cfc56696af068098"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "93d4e49fb4047354f3b81eb7f3c2f693953724f7570752578bd17284120abe6c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "430162984374b065af5b001c0d0807e5278e21afa52b0baf1ee18e27cc699220"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ebcdbc32c77e5ef45f06837d7ace54434211e235212cd343e8acc55eb4860f8a"
    sha256 cellar: :any,                 arm64_linux:       "0481558bac25f9b7ca40225157c59eb2194e946e9a51a4667c6067e636499fa3"
    sha256 cellar: :any,                 x86_64_linux:      "9ce4fa60abbb51f0ac7ad3370e9e8b1eac77073e23ca204dea8c581714a8e9fb"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    ldflags = %W[
      -X main.Version=#{version}
      -X main.CompiledBy=#{tap.user}
      -X main.GitCommit=#{tap.user}
      -X main.BuildTime=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"helm_ls")

    generate_completions_from_executable(bin/"helm_ls", shell_parameter_format: :cobra)
  end

  test do
    require "open3"

    assert_match version.to_s, shell_output("#{bin}/helm_ls version")

    json = <<~JSON
      {
        "jsonrpc": "2.0",
        "id": 1,
        "method": "initialize",
        "params": {
          "workspaceFolders": [
            {
              "uri": "file://#{testpath}"
            }
          ],
          "capabilities": {}
        }
      }
    JSON

    File.write("Chart.yaml", "")

    Open3.popen3("#{bin}/helm_ls", "serve") do |stdin, stdout|
      stdin.write "Content-Length: #{json.size}\r\n\r\n#{json}"

      assert_match(/^Content-Length: \d+/i, stdout.readline)
    end
  end
end
