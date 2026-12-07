class Ipsw < Formula
  desc "Research tool for iOS & macOS devices"
  homepage "https://blacktop.github.io/ipsw"
  url "https://github.com/blacktop/ipsw/archive/refs/tags/v3.1.759.tar.gz"
  sha256 "f62f1c6b984b98f834c018c3ee84fe03fd06042aa5a90e7afa8c818443f6e0bb"
  license "MIT"
  head "https://github.com/blacktop/ipsw.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "aa5c932056ebd62eb3be549882d12812fa1c8ae177010dfb432f0f18a7c017c7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6ed1c7fe78c7b60aab89a672bcac6cb7afdd309215db013ad2f396fba1a40679"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a2bbb4382b9985769dd733b2a7747f2989c092fd4e996852bd37b6679eb8a761"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fe1fc3605aacc6abe615a2a6b66c5b93fc7f2bb24442c37c8a4e89c7665e1afb"
    sha256 cellar: :any,                 arm64_linux:       "40de38eae9f2e017a417f5fb5fdc073fb15ba5e7f732d41a0d29455d42833e09"
    sha256 cellar: :any,                 x86_64_linux:      "27b0dccaee1b226c17e43c407ed1891721ab1a61fb1e80824a6fc57fc6462719"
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
