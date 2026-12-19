class Marmot < Formula
  desc "Open-source data catalog exposing metadata to AI agents"
  homepage "https://marmotdata.io"
  url "https://github.com/marmotdata/marmot/archive/refs/tags/v0.16.1.tar.gz"
  sha256 "826e4694c5f5bd694775b1aea19a2e996c3f621da2880116f1a8ad13f2fbf1e9"
  license "MIT"
  head "https://github.com/marmotdata/marmot.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "2fdbc334ce088cea11ff237749e04ea8e2d13cc1d3770f3786242babf7c55e28"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1d27e7e4dc410b5647e3e79374756f9480b4f9e4d29af9cf452ab8271d94eaf2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1d27e7e4dc410b5647e3e79374756f9480b4f9e4d29af9cf452ab8271d94eaf2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1d27e7e4dc410b5647e3e79374756f9480b4f9e4d29af9cf452ab8271d94eaf2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b19349396c277e88cf34c6ac0d06d7acf2d5b88c47497f97e8af49ed4e65a422"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "91fe35042f8819d1cc919acecf8a6097b847d49aa0d2002abcd445fca110bfce"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = %W[-X github.com/marmotdata/marmot/internal/cmd.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:), "./cmd"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/marmot version")
    assert_match "MARMOT_SERVER_ENCRYPTION_KEY", shell_output("#{bin}/marmot generate-encryption-key")
  end
end
