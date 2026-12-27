class EasCli < Formula
  desc "Command-line tool for working with Expo Application Services"
  homepage "https://docs.expo.dev/eas/"
  url "https://registry.npmjs.org/eas-cli/-/eas-cli-28.5.0.tgz"
  sha256 "961d49785e872f6a3328cfd9ee315ec9902209103f98a555fbb180711873154a"
  license "MIT"

  bottle do
    manifest_sha256 "c1437ac9e2d76d033fb544521136746b9291aebffc32b34d733dc266cc384291"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "405c678ce81ace9a82a967a9f752db5545afa51531209cf70517e41aecd989ec"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "405c678ce81ace9a82a967a9f752db5545afa51531209cf70517e41aecd989ec"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "405c678ce81ace9a82a967a9f752db5545afa51531209cf70517e41aecd989ec"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "39736f0bd8c323bbb311483ee554be96018a84598f7a057807e676d9dd06edbd"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "39736f0bd8c323bbb311483ee554be96018a84598f7a057807e676d9dd06edbd"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/eas --version")
    assert_match "Run this command inside a project directory",
                 shell_output("#{bin}/eas diagnostics 2>&1", 1)
  end
end
