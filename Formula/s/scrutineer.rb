class Scrutineer < Formula
  desc "Security through scrutiny"
  homepage "https://github.com/alpha-omega-security/scrutineer"
  url "https://github.com/alpha-omega-security/scrutineer/archive/refs/tags/v2026.12.19.1.tar.gz"
  sha256 "b7f337f544e20cdb32afceed787fcf60dd6c8e3474821e10aa50e6e543d79593"
  license "MIT"
  head "https://github.com/alpha-omega-security/scrutineer.git", branch: "main"

  bottle do
    manifest_sha256 "e8f20f7c537b0d8f8ef56b7bacfbbda4d871791ed81ee5fbb74112c42a8a4c40"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "185f6ff682f8560f74c001de14af0008781fb546c6425c79c2bce7786436046d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "185f6ff682f8560f74c001de14af0008781fb546c6425c79c2bce7786436046d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "185f6ff682f8560f74c001de14af0008781fb546c6425c79c2bce7786436046d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f091280f27aed84eb1c9923df741e3dd1fd02d8a2253220132b028f01578277c"
    sha256 cellar: :any,                 x86_64_linux:      "5c88ac113d8d3729b5151c5d170a34766dc1e695c52cf899bd2257aa907cfa3b"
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
