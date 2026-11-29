class Ipsw < Formula
  desc "Research tool for iOS & macOS devices"
  homepage "https://blacktop.github.io/ipsw"
  url "https://github.com/blacktop/ipsw/archive/refs/tags/v3.1.754.tar.gz"
  sha256 "2facf4e7490bd94f8600cf79372fa295774a054005c88831f52c9584cfcfc61f"
  license "MIT"
  head "https://github.com/blacktop/ipsw.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "81627e17141a5bcae210ad673ef361917d57b8b1277322d284858f652f176a11"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bd5055e1743405b734be9ea95201939cedc6bd08b64751ebdf699988b0d8f299"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0ff958a8a7a383a6baaea135d68fff4fb9294f4f612277de2ef890203f5d4f45"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f559fbd7580e8cbfe7c0effdf1742e6a184c900eb4f45242947269ba68f50d98"
    sha256 cellar: :any,                 arm64_linux:       "5794ca7dc4472ad3bbe5041101dc276f7de649c3c4bdeb34cb2cfc553a98e35c"
    sha256 cellar: :any,                 x86_64_linux:      "32724ffce6529de30b1ae923648c808d7aac9c58f6ef1b67c0d5556eadfffd30"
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
