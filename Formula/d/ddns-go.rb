class DdnsGo < Formula
  desc "Simple and easy-to-use DDNS"
  homepage "https://github.com/jeessy2/ddns-go"
  url "https://github.com/jeessy2/ddns-go/archive/refs/tags/v7.0.5.tar.gz"
  sha256 "1838656ca6837692d63675f09ba1cc907aad0bc4c6ea7e38117ca6623683a677"
  license "MIT"
  head "https://github.com/jeessy2/ddns-go.git", branch: "master"

  bottle do
    manifest_sha256 "a8d3f091f3569c9539cbe857e21a430e6d491c4ded9c688d334aed3fae4a3e35"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b6dbb0e29b618b2c31cd1435713d17a00d4b367a13258043134e6f9016cdb08e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b6dbb0e29b618b2c31cd1435713d17a00d4b367a13258043134e6f9016cdb08e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b6dbb0e29b618b2c31cd1435713d17a00d4b367a13258043134e6f9016cdb08e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a647ba696bd967ba92b9792be49b84cf61226152f2ba298351b6ad78a3469e98"
    sha256 cellar: :any,                 x86_64_linux:      "4f6f9af15940b416750ef878ef39504eca89c3b551e86bb9e08c091eb0231eaa"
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
