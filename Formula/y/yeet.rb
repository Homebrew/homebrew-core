class Yeet < Formula
  desc "Packaging tool that lets you declare build instructions in JavaScript"
  homepage "https://github.com/TecharoHQ/yeet"
  url "https://github.com/TecharoHQ/yeet/archive/refs/tags/v0.15.0.tar.gz"
  sha256 "2d411cdae1dbf44ab851e2c7d3a94fd53ba1b8c8bec24696ba08f31a72aa30ca"
  license "MIT"
  head "https://github.com/TecharoHQ/yeet.git", branch: "main"

  bottle do
    manifest_sha256 "d1005ee314ca3d67e7b7cf4fb457c3821443f9527744e6a4beec839dc63802c0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "63c943185b4700d8b33baef89e766abb1ffbd8f2211cf110e63f66e60aacf872"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "63c943185b4700d8b33baef89e766abb1ffbd8f2211cf110e63f66e60aacf872"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "63c943185b4700d8b33baef89e766abb1ffbd8f2211cf110e63f66e60aacf872"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d5c93125592f8c11a8e7279ddcb183f0dc6f924326c4f2e4e066bdabe4ab79a9"
    sha256 cellar: :any,                 x86_64_linux:      "70ed5223d1ff1aeb0d6f4c9a7d74572798eb9a233bfe426c9204d0beb6a3689a"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/TecharoHQ/yeet.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:), "./cmd/yeet"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/yeet -version")

    output = "open yeetfile.js: no such file or directory"
    assert_match output, shell_output("#{bin}/yeet 2>&1", 1)
  end
end
