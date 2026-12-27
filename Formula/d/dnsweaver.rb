class Dnsweaver < Formula
  desc "Automatic DNS records for containers, VMs and clusters"
  homepage "https://maxfield-allison.github.io/dnsweaver/"
  url "https://github.com/maxfield-allison/dnsweaver/archive/refs/tags/v3.7.1.tar.gz"
  sha256 "41cc3ea793874eb526acf79d675211ab5f1a05f20c6311232287116b6c5c4042"
  license "MIT"

  bottle do
    manifest_sha256 "f89ee8d497b39bb7cadd6e3962581222965c92eb4ccc6f7a74cd5e44aa10ad67"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c497618b4d10380765e96da3e78fcd94f68cff13ac7e74d75d5aa3e7c6620ffd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "518db2429d4ed949fe8b342b6201010115a21aad7f668da8d7f65c35bbe27bb1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1d417fce02bef2dd6a6dbd8c4a36366985e462645fd280aaebeff69624abed62"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "84868f2dbd82be18b06f1620a8bf459918721a4d62cab726454031a9573f093f"
    sha256 cellar: :any,                 x86_64_linux:      "1989ef9665bc23b08f97fd34a484e7ff91468cae895b1f7e026cfdf995d0c74a"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.Version=v#{version}
      -X main.BuildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/dnsweaver"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dnsweaver --version")

    # With no provider configured, validation must fail and say why.
    output = shell_output("#{bin}/dnsweaver --validate 2>&1", 1)
    assert_match "no providers configured", output
  end
end
