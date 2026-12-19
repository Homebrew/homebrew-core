class DdnsGo < Formula
  desc "Simple and easy-to-use DDNS"
  homepage "https://github.com/jeessy2/ddns-go"
  url "https://github.com/jeessy2/ddns-go/archive/refs/tags/v6.18.3.tar.gz"
  sha256 "3c5fbf0470ffb38f8503a955a1bb7f656cacb701ba9114f9e1e7d6a568e3095d"
  license "MIT"
  head "https://github.com/jeessy2/ddns-go.git", branch: "master"

  bottle do
    manifest_sha256 "b708832c0f7088c73b0ff52627893b851aafbb477a276a6c2ff8c1a8094c19e5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bcc5d717205b09f29696d0a6267ef984435e07d875e1342596c0afe08af33472"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bcc5d717205b09f29696d0a6267ef984435e07d875e1342596c0afe08af33472"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bcc5d717205b09f29696d0a6267ef984435e07d875e1342596c0afe08af33472"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "44c4b370da3ff248d187de977f5674845cb6082c03c99a50fb87d5796cb495a3"
    sha256 cellar: :any,                 x86_64_linux:      "22676db59e60449bc6607f06dc5377c74f11ba36a80978010a091f6b3f7ffe1e"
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
