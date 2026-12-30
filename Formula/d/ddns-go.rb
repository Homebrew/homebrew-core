class DdnsGo < Formula
  desc "Simple and easy-to-use DDNS"
  homepage "https://github.com/jeessy2/ddns-go"
  url "https://github.com/jeessy2/ddns-go/archive/refs/tags/v7.0.2.tar.gz"
  sha256 "ffdaad8178354e8bda08ce176443498548b1624ed35c2bd24f79ed04b53a3b33"
  license "MIT"
  head "https://github.com/jeessy2/ddns-go.git", branch: "master"

  bottle do
    manifest_sha256 "fa3cf9d9c642ab773a340d626744c99158ab7eab52cbe4493279d7c844ef661a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "439b4aeb44baf62a1ce1f49cb86789be574dca35ab8635b413d0a7e529d39040"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "439b4aeb44baf62a1ce1f49cb86789be574dca35ab8635b413d0a7e529d39040"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "439b4aeb44baf62a1ce1f49cb86789be574dca35ab8635b413d0a7e529d39040"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8c7a8514d6d1937dbbd4d4bd60ef93e0a735f5ab919e17814a19ba7daa2d86ec"
    sha256 cellar: :any,                 x86_64_linux:      "d76f144cf5981521789b799fe5fca22dc579dbbf60ffd80d2204e1cfb4903aa8"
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
