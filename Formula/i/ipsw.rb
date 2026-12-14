class Ipsw < Formula
  desc "Research tool for iOS & macOS devices"
  homepage "https://blacktop.github.io/ipsw"
  url "https://github.com/blacktop/ipsw/archive/refs/tags/v3.1.762.tar.gz"
  sha256 "293f3fa269e82e7bcd8f18ffc76c5b8ba30a0406e6dc9f76ceefedb0994e945d"
  license "MIT"
  head "https://github.com/blacktop/ipsw.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "9b21a197ff81087e34c4bda4b0368e9cb7a838062d855561f5c49ba3318a241f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6894a47a6ed27c4340f1d90d6d2eb36725f3ad28efa7e0b17a47391eca8e967e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "834663d459a7da54ebeb6ff4f2034710d0cb59f3ff2f51ba0965458b45b3e980"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8fc78572223dda918735fb1c0cc32427d0d8e4ffeb537e4252eac0c1f774969a"
    sha256 cellar: :any,                 arm64_linux:       "043b6539925c49851f379deaec00bb532b0e8ab5d0e57dcee70718db3b23f8a0"
    sha256 cellar: :any,                 x86_64_linux:      "90aa8391e341834dd8e9ca56f6e01f5b92b672ba7fb13e43fcb482f134586d32"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    ldflags = %W[
      -X github.com/blacktop/ipsw/cmd/ipsw/cmd.AppVersion=#{version}
      -X github.com/blacktop/ipsw/cmd/ipsw/cmd.AppBuildCommit=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/ipsw"
    generate_completions_from_executable(bin/"ipsw", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ipsw version")

    assert_match "iPad Pro (12.9-inch) (6th gen)", shell_output("#{bin}/ipsw device-list")
  end
end
