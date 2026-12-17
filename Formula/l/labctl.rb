class Labctl < Formula
  desc "CLI tool for interacting with iximiuz labs and playgrounds"
  homepage "https://labs.iximiuz.com/playgrounds"
  url "https://github.com/iximiuz/labctl/archive/refs/tags/v0.1.126.tar.gz"
  sha256 "c4b1706ae119bc0c0b4074174140168c648f94f41d1972e67f7eb9e33cb30f4e"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "7f692a9a8513b1c8d2b4bd5af4c5c01b0f12fe89ed160e53334832b1474c2fbd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "67a52539bf3226302c12e0e5084ac2683c06d2a05cc3c52b25c28e42084fa32b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "67a52539bf3226302c12e0e5084ac2683c06d2a05cc3c52b25c28e42084fa32b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "67a52539bf3226302c12e0e5084ac2683c06d2a05cc3c52b25c28e42084fa32b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "13c580a3cf4c1cfb15265375155455fa5e43ffe4811d4c9f75ee7e2143ebee12"
    sha256 cellar: :any,                 x86_64_linux:      "93e2710481826a9248faa2469c0992c7ec2bfe1a1f0678ac4510dcf19800929b"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=#{tap.user}
      -X main.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/labctl --version")

    assert_match "Not logged in.", shell_output("#{bin}/labctl auth whoami 2>&1")
    assert_match "authentication required.", shell_output("#{bin}/labctl playground list 2>&1", 1)
  end
end
