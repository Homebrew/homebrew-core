class DdnsGo < Formula
  desc "Simple and easy-to-use DDNS"
  homepage "https://github.com/jeessy2/ddns-go"
  url "https://github.com/jeessy2/ddns-go/archive/refs/tags/v6.18.5.tar.gz"
  sha256 "28546a6434b9ad75b3e60788dfcc06671f17e03e0b3f5e0a54379bc6630c3916"
  license "MIT"
  head "https://github.com/jeessy2/ddns-go.git", branch: "master"

  bottle do
    manifest_sha256 "d0d337b582ad67db8f0d6dfb03ad30652f4e11b0876b28784b5aa04f46652e86"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "81b9e431de1a73deb0e1208758825810d4be1a2e7aea84b5fc03c9e6465ac50c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "81b9e431de1a73deb0e1208758825810d4be1a2e7aea84b5fc03c9e6465ac50c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "81b9e431de1a73deb0e1208758825810d4be1a2e7aea84b5fc03c9e6465ac50c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c6683d1a18956006c70be98e361c4b062a0f911f773e2a1e2cdbbefc3887257b"
    sha256 cellar: :any,                 x86_64_linux:      "758b135d23ce2d2e0c7a2c5833d46f40b6f750b13dbdb6674be69ed5b61cc54d"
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
