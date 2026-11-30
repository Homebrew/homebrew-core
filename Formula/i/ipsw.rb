class Ipsw < Formula
  desc "Research tool for iOS & macOS devices"
  homepage "https://blacktop.github.io/ipsw"
  url "https://github.com/blacktop/ipsw/archive/refs/tags/v3.1.756.tar.gz"
  sha256 "2754cf044104e85ea28ad0c6411f1246bb2366f5cfc1c22b9aad6cf217e13212"
  license "MIT"
  head "https://github.com/blacktop/ipsw.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "1e8a5adf1a8aeec7dd7f6d9a5292b554e68fab221d01506c5bd450361421e9a6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9f7ab4ca7f977135623e5eb8d8638c21bbaf2f27a078deb0a6a37d51e1324ab6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "811ee19a31d543f1f1218e8d9ff9735ecce23c34a4d172afa010afeae437fa60"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0631b005bf9daddf6d47b9aa7ce408712c6d93430283aa164b3d3b3b281a9972"
    sha256 cellar: :any,                 arm64_linux:       "83d815dd41e6d06f94fd68f3d0e8dbf2799522523038d2b5de2e43c8f961b485"
    sha256 cellar: :any,                 x86_64_linux:      "5a4af7b4b197e3fe493a4445a914523e342cb67884f7d6621fb1aba3dfc73e8f"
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
