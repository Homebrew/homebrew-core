class DdnsGo < Formula
  desc "Simple and easy-to-use DDNS"
  homepage "https://github.com/jeessy2/ddns-go"
  url "https://github.com/jeessy2/ddns-go/archive/refs/tags/v7.0.8.tar.gz"
  sha256 "f6846ee150603b30358bc441cbe3c96d9cdb7b4fea119701fbc31507f47485bc"
  license "MIT"
  head "https://github.com/jeessy2/ddns-go.git", branch: "master"

  bottle do
    manifest_sha256 "115611571a73494592fd89bb3bb921ff2f10f61c3d8c4fe2b286049c1912f79c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "84508963f63ddbe9ab33e019f3918eeb612f071a7732918b4315d81d4be854b1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "84508963f63ddbe9ab33e019f3918eeb612f071a7732918b4315d81d4be854b1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "84508963f63ddbe9ab33e019f3918eeb612f071a7732918b4315d81d4be854b1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "57876558a5954c548f8f0c832662ecd7d5a698fe4bef5349e0c5674becabd313"
    sha256 cellar: :any,                 x86_64_linux:      "6496f124b781279f3d9c660d8a0b6fefed104f24b97085d6faf6e030545f280d"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=v#{version}
      -X main.buildTime=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ddns-go -v")

    port = free_port
    with_test_process(bin/"ddns-go", "-l", ":#{port}", "-c", testpath/"ddns-go.yaml") do
      sleep 1

      system "curl", "--silent", "localhost:#{port}/clearLog"
      output = shell_output("curl --silent localhost:#{port}/logs")
      assert_match "Temporary Redirect", output
    end
  end
end
