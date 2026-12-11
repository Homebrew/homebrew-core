class Scrutineer < Formula
  desc "Security through scrutiny"
  homepage "https://github.com/alpha-omega-security/scrutineer"
  url "https://github.com/alpha-omega-security/scrutineer/archive/refs/tags/v2026.12.05.1.tar.gz"
  sha256 "a7ddbc276a136353ed861a8114f6d90d8e6b79a1f90b3b5eebbddc58eaf98fb6"
  license "MIT"
  head "https://github.com/alpha-omega-security/scrutineer.git", branch: "main"

  bottle do
    manifest_sha256 "1d782b39fd020ec3221c2e9b58c24f70a828ef6dcbad9ed757dfd34320c366f9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f0c92cc14e618d08710a4958e2fb14f00c98124416cbabcd5fce1efcce3d030f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f0c92cc14e618d08710a4958e2fb14f00c98124416cbabcd5fce1efcce3d030f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f0c92cc14e618d08710a4958e2fb14f00c98124416cbabcd5fce1efcce3d030f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "293aa762a462f8cd54cd97d767c8885ec863b444a222af513916b5ee668bd10d"
    sha256 cellar: :any,                 x86_64_linux:      "06377da1f273b15286b3b8bc5e4143c0200ba3f613af9ed8a6ccedd4c1f5c1e1"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=#{tap.user}
      -X main.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/scrutineer"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/scrutineer version")

    output = shell_output("#{bin}/scrutineer -runtime brew 2>&1", 1)
    assert_match "runtime: must be \\\"docker\\\", \\\"podman\\\", or \\\"apple\\\"", output
  end
end
