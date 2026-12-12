class Buildkite < Formula
  desc "Work with Buildkite from the command-line"
  homepage "https://github.com/buildkite/cli"
  url "https://github.com/buildkite/cli/archive/refs/tags/v3.75.0.tar.gz"
  sha256 "c53961ec6bbe509f10aa41e227a57296602859fa81f31c5700a54c7069206dac"
  license "MIT"
  head "https://github.com/buildkite/cli.git", branch: "main"

  bottle do
    manifest_sha256 "bbeba51fee2f59dcd1f8dd7184733769076c9d157179cfda8f947fed9a5a32b1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e9bb8839c982fbca3dbe416b2a5a0552d8c4e47743b591a6782af348afeed57a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e9bb8839c982fbca3dbe416b2a5a0552d8c4e47743b591a6782af348afeed57a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e9bb8839c982fbca3dbe416b2a5a0552d8c4e47743b591a6782af348afeed57a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cbd46af29f509a92ff3bd61fb51b52d2dc68e71010ac03e84eab95566a9f3a30"
    sha256 cellar: :any,                 x86_64_linux:      "0f32ea439e0705148c296d805ec2a04f32ea47e62cf2cfcdab12732f8cf3f71e"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-s -w -X github.com/buildkite/cli/v3/cmd/version.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "."
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/buildkite --version")

    system bin/"buildkite", "config", "set", "output_format", "yaml", "--local"
    assert_equal "yaml", shell_output("#{bin}/buildkite config get output_format").strip
  end
end
