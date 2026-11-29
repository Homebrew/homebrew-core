class Dnote < Formula
  desc "Simple command-line notebook"
  homepage "https://www.getdnote.com"
  url "https://github.com/dnote/dnote/archive/refs/tags/cli-v0.19.0.tar.gz"
  sha256 "072b61dbd5820f7cd9c1648fed2a8591651f72da4196684a88a073ac6043bf1d"
  license "Apache-2.0"
  head "https://github.com/dnote/dnote.git", branch: "master"

  livecheck do
    url :stable
    regex(/^cli[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a2261764968294c5f094843930d113492cd342b2e3b65615d10a6a2d1f6f249b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "27420ee17b65ef1aff4354988cfce08638bc5a6adc3a5ed89950ae9334513ae8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f8040f5b0f605e384a16dfff0f2ecf9af6511489d047e064d8e6fe7be73e5510"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c27ee958e04c3adafab6c9a869d8a903f88a9eac0ca9fd92fc167aeb29dfdc04"
    sha256 cellar: :any,                 arm64_linux:       "54442fe640cc5d081122af2fd921323c0c2011209a1242ac6f8d48282b18206a"
    sha256 cellar: :any,                 x86_64_linux:      "e996476e0c0fd896976c9349cd677129ec782122b10680970280b6ea322e78d5"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    ldflags = "-X main.versionTag=#{version} -X main.apiEndpoint=http://localhost:3001/api"
    system "go", "build", *std_go_args(ldflags:, tags: "fts5"), "./pkg/cli"
  end

  test do
    ENV["XDG_CONFIG_HOME"] = testpath
    ENV["XDG_DATA_HOME"] = testpath
    ENV["XDG_CACHE_HOME"] = testpath

    assert_match version.to_s, shell_output("#{bin}/dnote version")

    desc = "Check disk usage with df -h"
    system bin/"dnote", "add", "linux", "-c", desc
    assert_match desc, shell_output("#{bin}/dnote view linux")
    assert_match desc, shell_output("#{bin}/dnote find 'disk usage'")
  end
end
