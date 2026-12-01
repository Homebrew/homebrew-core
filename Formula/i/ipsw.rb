class Ipsw < Formula
  desc "Research tool for iOS & macOS devices"
  homepage "https://blacktop.github.io/ipsw"
  url "https://github.com/blacktop/ipsw/archive/refs/tags/v3.1.757.tar.gz"
  sha256 "6836ef33c23da82763d680ce2b839b0a33afd470769c1a31a467daf94c030535"
  license "MIT"
  head "https://github.com/blacktop/ipsw.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "1b4df3224d91f393cf2b95d40adfadef265f8423695c0850901bf95d664e8123"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4baffc677a42d731c7c0620e31ee3018cc0665152485627098d5c11b0052e63e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "477b19214843ea67d614374d0b0c7c31983aeededf62a37c1c6ffce2cec46c39"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f1ddef0bce3faa0cb171e45cbe9c6a4ea1aa8ef00cf06aa13450c10a4d00ff9c"
    sha256 cellar: :any,                 arm64_linux:       "ac8d65f2389af9cd44b7ae5d285668078d89e29fb3449bcb4acdec96a5e136f5"
    sha256 cellar: :any,                 x86_64_linux:      "a8166d81a908d2d46b8212e5479f16d6b625649d33071d2231b10c57ab9b0de2"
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
