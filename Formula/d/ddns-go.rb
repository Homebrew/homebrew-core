class DdnsGo < Formula
  desc "Simple and easy-to-use DDNS"
  homepage "https://github.com/jeessy2/ddns-go"
  url "https://github.com/jeessy2/ddns-go/archive/refs/tags/v7.0.10.tar.gz"
  sha256 "ddc0a55fcb99dc288734b62e1aa2e1ce0360a1b713878eead118d7b2e3ccb906"
  license "MIT"
  head "https://github.com/jeessy2/ddns-go.git", branch: "master"

  bottle do
    manifest_sha256 "a5a2f85184947481691e0b090b044a2133c605edef7fa9702f613c4a5624f884"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c902426168e68f51d8af194f2e3ed8334fa7fb63ac81e1808fe80972479aefa3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c902426168e68f51d8af194f2e3ed8334fa7fb63ac81e1808fe80972479aefa3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c902426168e68f51d8af194f2e3ed8334fa7fb63ac81e1808fe80972479aefa3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0d9e0f687691a31a651308bacdee52a018b5c07fb1c6419809d5ad3527608e8c"
    sha256 cellar: :any,                 x86_64_linux:      "58af6649198fe4ce632fdb73fb56f29bde30d8576888a110d2438f1adfbc7179"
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
