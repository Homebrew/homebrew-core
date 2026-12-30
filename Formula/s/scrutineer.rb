class Scrutineer < Formula
  desc "Security through scrutiny"
  homepage "https://github.com/alpha-omega-security/scrutineer"
  url "https://github.com/alpha-omega-security/scrutineer/archive/refs/tags/v2026.12.28.1.tar.gz"
  sha256 "fbcd8fe04c791797f5df79a7c889d4d058de05e6bc339793614623615250fac9"
  license "MIT"
  head "https://github.com/alpha-omega-security/scrutineer.git", branch: "main"

  bottle do
    manifest_sha256 "519c2df20a9366d62e0d489f16c8f1445aeb42db1edc9b63807f2eecc541ae45"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "95901af099b9b514b8efabd890fafe712db3529aa700571e2fa1c2b0205cf06b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "95901af099b9b514b8efabd890fafe712db3529aa700571e2fa1c2b0205cf06b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "95901af099b9b514b8efabd890fafe712db3529aa700571e2fa1c2b0205cf06b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "894dd7159898f0d5af859b215540a8ddad5512a3af9060639f23c33a96e9dbb1"
    sha256 cellar: :any,                 x86_64_linux:      "d9de4b41381d40352fcceb46581a2e2288a552b6b1c656a1e4dc86526bfb1862"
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
