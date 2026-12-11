class DdnsGo < Formula
  desc "Simple and easy-to-use DDNS"
  homepage "https://github.com/jeessy2/ddns-go"
  url "https://github.com/jeessy2/ddns-go/archive/refs/tags/v6.18.1.tar.gz"
  sha256 "7a26e59833bada179422d7d1777400edcb9f181736e5f0b9c98b8bdcb66cefd2"
  license "MIT"
  head "https://github.com/jeessy2/ddns-go.git", branch: "master"

  bottle do
    manifest_sha256 "db292c11ccad59f8c4d17c422b957e746af1f4fbf713e96d5910211909068ba7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e24e18be329d5e62ba58e9218a3bacf645a0e78845d25e1e2fbdbe59a6371942"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e24e18be329d5e62ba58e9218a3bacf645a0e78845d25e1e2fbdbe59a6371942"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e24e18be329d5e62ba58e9218a3bacf645a0e78845d25e1e2fbdbe59a6371942"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cd7b089b90f1adeffefddc46e25902dc2ae7007a8a38897b90c7a56c7d221c34"
    sha256 cellar: :any,                 x86_64_linux:      "0c641ac24be765bddfab6c7603988270dac56db6d8cede8cbade7889cd4a127b"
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
