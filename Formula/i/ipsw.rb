class Ipsw < Formula
  desc "Research tool for iOS & macOS devices"
  homepage "https://blacktop.github.io/ipsw"
  url "https://github.com/blacktop/ipsw/archive/refs/tags/v3.1.758.tar.gz"
  sha256 "8488ead78f2787462b876bdfdf1b6cfa47035ee327281a3f29467e8924706519"
  license "MIT"
  head "https://github.com/blacktop/ipsw.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "589b6503eb5f5877481e0de26a3ddf015c241296b572f9d7724d8ecf0f32b24c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "593dc567f41f1d031d1e6c2fa86cc95cdc7666b2f12c56d7a1c1591fff1c936b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "90f03a0517e05e852cea440927a9f7e5790c56692dba8f917d47ef254f8257b3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f441c6a33ad1c117b5a92fdaaa7508b23e8715c780ca629e7a338f4bf66b769d"
    sha256 cellar: :any,                 arm64_linux:       "3c83eec353c229c12e27b49d952457ad6c71161de0908679923a514555cbb55a"
    sha256 cellar: :any,                 x86_64_linux:      "1003c812e33c8e6de84cb1c7f90ed7a5faa11c907f42137f258da8cd9419b5eb"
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
