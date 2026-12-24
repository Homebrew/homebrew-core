class DdnsGo < Formula
  desc "Simple and easy-to-use DDNS"
  homepage "https://github.com/jeessy2/ddns-go"
  url "https://github.com/jeessy2/ddns-go/archive/refs/tags/v6.18.4.tar.gz"
  sha256 "3046555999762598b722eaeb6f57e5f0b0e82d90af48bb05c354b514e174be44"
  license "MIT"
  head "https://github.com/jeessy2/ddns-go.git", branch: "master"

  bottle do
    manifest_sha256 "f74eab05f9221e2377ef3301c50174eaeb898d6dffd2c188712230b5d6ff33e3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "16f655b422be0bc8efb60f6e02627e55d3bfa87a26ccd61e336311442d87e9fc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "16f655b422be0bc8efb60f6e02627e55d3bfa87a26ccd61e336311442d87e9fc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "16f655b422be0bc8efb60f6e02627e55d3bfa87a26ccd61e336311442d87e9fc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8b3a52ef20b507fe013214ae6feb5e0654ecee08a9773b8e30f24e4b53fb8dcd"
    sha256 cellar: :any,                 x86_64_linux:      "cee4e3ecc68d06e45047c4863624efe38e6c2b0983fcc0871021071d215b6c55"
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
