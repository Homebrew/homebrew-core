class Harsh < Formula
  desc "Habit tracking for geeks"
  homepage "https://github.com/wakatara/harsh"
  url "https://github.com/wakatara/harsh/archive/refs/tags/v0.14.7.tar.gz"
  sha256 "fe2b6c1f086fa838e5a8c0f546fc070500a010d59ed58d40c50d1b23420ac158"
  license "MIT"
  head "https://github.com/wakatara/harsh.git", branch: "master"

  bottle do
    manifest_sha256 "bb4e3440c7de747e70a13be641d59a63890b2430887778f020d6b1d64c941b61"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "14c3e3689d8e18ff2edbebc94758138f578d489b07e75cc721c4734dbb754665"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "14c3e3689d8e18ff2edbebc94758138f578d489b07e75cc721c4734dbb754665"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "14c3e3689d8e18ff2edbebc94758138f578d489b07e75cc721c4734dbb754665"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2e3542fc7c2825130cab04275dbd8996b2e5a378c902c2b1a24b5010cc9cac60"
    sha256 cellar: :any,                 x86_64_linux:      "34caf87452d479b150f7d23f06f64fc763cb6736bd8701496273d29fed764924"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X github.com/wakatara/harsh/cmd.version=#{version}")
    generate_completions_from_executable(bin/"harsh", shell_parameter_format: :cobra)
  end

  test do
    assert_match "Welcome to harsh!", shell_output("#{bin}/harsh todo")
    assert_match version.to_s, shell_output("#{bin}/harsh --version")
  end
end
