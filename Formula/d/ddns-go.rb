class DdnsGo < Formula
  desc "Simple and easy-to-use DDNS"
  homepage "https://github.com/jeessy2/ddns-go"
  url "https://github.com/jeessy2/ddns-go/archive/refs/tags/v7.0.1.tar.gz"
  sha256 "237a72e48849cffc4cf8feba647c5d4c762fef7d202fbdbd579cecc272f738cc"
  license "MIT"
  head "https://github.com/jeessy2/ddns-go.git", branch: "master"

  bottle do
    manifest_sha256 "235b9d5b03ee18cb1fb37c5481d7c215ee18cb1be7fe8b46af7b8c54cd1c44c0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8d078b9a2eba1b87073696ad341bed1005f7143f0af42d1ce37938a70fc93692"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8d078b9a2eba1b87073696ad341bed1005f7143f0af42d1ce37938a70fc93692"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8d078b9a2eba1b87073696ad341bed1005f7143f0af42d1ce37938a70fc93692"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4611c1c8c4b54cc7a8213193326dd0a82956c935de597b3150bf1733e542079c"
    sha256 cellar: :any,                 x86_64_linux:      "fb0264c28b3351145e29f21a9adeddca88b0af9e5616b1be182f8387e6cbffb8"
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
