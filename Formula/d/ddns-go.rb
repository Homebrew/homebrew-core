class DdnsGo < Formula
  desc "Simple and easy-to-use DDNS"
  homepage "https://github.com/jeessy2/ddns-go"
  url "https://github.com/jeessy2/ddns-go/archive/refs/tags/v7.0.10.tar.gz"
  sha256 "ddc0a55fcb99dc288734b62e1aa2e1ce0360a1b713878eead118d7b2e3ccb906"
  license "MIT"
  head "https://github.com/jeessy2/ddns-go.git", branch: "master"

  bottle do
    manifest_sha256 "4c558a56b5c75f59276cb04ecff3f3bf4e616958c14b07fc839aea6bbe2bdaa9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8629e429f696a149800ff9b63f96c8208683c8614ad7abc74a6b3d7daf2c9d94"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8629e429f696a149800ff9b63f96c8208683c8614ad7abc74a6b3d7daf2c9d94"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8629e429f696a149800ff9b63f96c8208683c8614ad7abc74a6b3d7daf2c9d94"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1477815bb203031937c51eb16d168253ea9c99ca50a4edad2955be5c158e853b"
    sha256 cellar: :any,                 x86_64_linux:      "0e3baba50f1894af2eac664d8129dc7d21c96f3c35d9c9ce669def78959360df"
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
