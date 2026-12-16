class Ipsw < Formula
  desc "Research tool for iOS & macOS devices"
  homepage "https://blacktop.github.io/ipsw"
  url "https://github.com/blacktop/ipsw/archive/refs/tags/v3.1.763.tar.gz"
  sha256 "820e6d1a6dc67246e7d206780e838b1e2e7d97b13d671bc0d18bdae35a125f29"
  license "MIT"
  head "https://github.com/blacktop/ipsw.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "2a445846bb799b070cd3836c3cb9f88d7cf610ebdac419b78c1a33f989bc0db5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d3c82f1f1225b7c2208ac1b3770b1bd76fed4688dd8aa9ed634181a5af062565"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "649e7377bf62dcfe04df7b87c639e2e3191188c9570d874ca988a53c5813b8af"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ec1c6d9ad64ceb06a1c924b9063b516f5fc7b01146d15d5a03a37f3f4b00bbe9"
    sha256 cellar: :any,                 arm64_linux:       "008bb344d3ec907323cec23d0727f7ddfe8039a41bf94674093fb2c2e6f74f70"
    sha256 cellar: :any,                 x86_64_linux:      "06129922680424106a3f98736ff84f4cc92cee25e83f932fd2c2351606b277ba"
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
