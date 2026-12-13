class Ipsw < Formula
  desc "Research tool for iOS & macOS devices"
  homepage "https://blacktop.github.io/ipsw"
  url "https://github.com/blacktop/ipsw/archive/refs/tags/v3.1.761.tar.gz"
  sha256 "2041d01093eddd6b7f593dfed11cc14cb8bd478ca173ed00303bc3884d7a1cf2"
  license "MIT"
  head "https://github.com/blacktop/ipsw.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "3a48ad2da76ec109716481ec8da4d089bf906230c43b22e25baee37d4be81188"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "92cffcb46a983386147cbbd91b6fbef24de51acdb01b3d2dda9e660b99182d60"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "68850455f779c329fb14f977fd5510aecfb4084393b52419cd15fac16f74d8d9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9cb2db66d290afd83214b20c4ea363c448edc3648039af0dc763d0d82dab0de4"
    sha256 cellar: :any,                 arm64_linux:       "764f6de3576e4e8a3c855cc8820555cdc976fd16c341f04c8485a97869777a95"
    sha256 cellar: :any,                 x86_64_linux:      "c5a170667656aaf71f0f41e18f8a1efd65092f7cbcc56f467c2fa7d8c7311bbb"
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
