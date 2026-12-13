class DdnsGo < Formula
  desc "Simple and easy-to-use DDNS"
  homepage "https://github.com/jeessy2/ddns-go"
  url "https://github.com/jeessy2/ddns-go/archive/refs/tags/v6.18.2.tar.gz"
  sha256 "3c16cf58bc46fc46ecefd0035124878c5449e6f1d7a4175702d2f8656716311d"
  license "MIT"
  head "https://github.com/jeessy2/ddns-go.git", branch: "master"

  bottle do
    manifest_sha256 "5d0aa94c1feabec3449672275fb86d90c1657d4ae7b1baef5db514bc6bf3d796"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "34d28cf6c47c70021451f7fded5d1b927a898541e5965ea704bf6fe03157cb5a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "34d28cf6c47c70021451f7fded5d1b927a898541e5965ea704bf6fe03157cb5a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "34d28cf6c47c70021451f7fded5d1b927a898541e5965ea704bf6fe03157cb5a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1623c67fece9262c9644ba894777639e5e14688c54af1fca550f3600cac9b0a8"
    sha256 cellar: :any,                 x86_64_linux:      "10ff516529f511218c683cfbba386bb6e35e49b76b240576d34a4af763408a85"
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
