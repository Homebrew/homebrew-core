class Ipsw < Formula
  desc "Research tool for iOS & macOS devices"
  homepage "https://blacktop.github.io/ipsw"
  url "https://github.com/blacktop/ipsw/archive/refs/tags/v3.1.760.tar.gz"
  sha256 "06251bd1538d9554ae2faa592ede92e249e27b2e31af60ff0bc49192eaaa6091"
  license "MIT"
  head "https://github.com/blacktop/ipsw.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a1b74420fd89e45a3a3f3d64c063cbc1afdb78fd0f3787ea8598300ed46a1779"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1c05628f74c6a84e06bfc4cb18766520cb701d91cc6de77b25e8dab1b62224a3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3ef155d9224b943c28e56adc3a18a4fbbb6446877ee5e556a85b80203e71081f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a00d599a0ae619f7f7278cee633c45a4768e2ff7bc566b1ab91344adf3207a7e"
    sha256 cellar: :any,                 arm64_linux:       "b450f21694b4bfad7e59d26901457d8302e9ebf1b48da24a7e19df2ba75bcc2f"
    sha256 cellar: :any,                 x86_64_linux:      "b44795efcb1aaf0d13abc809ad84b206390a022c3099ad25445345f3eadde84d"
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
