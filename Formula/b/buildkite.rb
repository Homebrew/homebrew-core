class Buildkite < Formula
  desc "Work with Buildkite from the command-line"
  homepage "https://github.com/buildkite/cli"
  url "https://github.com/buildkite/cli/archive/refs/tags/v3.77.0.tar.gz"
  sha256 "b8cf06e1246e633b4c9a348ee57c69db7ec4c87218ab110d2562b6c6e384d6f3"
  license "MIT"
  head "https://github.com/buildkite/cli.git", branch: "main"

  bottle do
    manifest_sha256 "c500911390fc77dca4d6a5d85ae896b9bf18a3b4c0308e8d05204c91ed439a5e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "799b0015166dbca6d5e5c44e455196814932d9eadbdffdfb6d8f2d4bfab78ec8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "799b0015166dbca6d5e5c44e455196814932d9eadbdffdfb6d8f2d4bfab78ec8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "799b0015166dbca6d5e5c44e455196814932d9eadbdffdfb6d8f2d4bfab78ec8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1c7f2fbb1462824c4c8caeeb591559bd6050750b1d0323a0d87d13fa6148f923"
    sha256 cellar: :any,                 x86_64_linux:      "3872b7cf7c0aacab17f72bff4a6aef2662d4abebdd65662603dead56b802d09c"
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
