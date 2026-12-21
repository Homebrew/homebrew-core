class Lfk < Formula
  desc "Terminal user interface for navigating and managing Kubernetes clusters"
  homepage "https://github.com/janosmiko/lfk"
  url "https://github.com/janosmiko/lfk/archive/refs/tags/v0.19.27.tar.gz"
  sha256 "7bb7640db514abc67cd2197d0dce989ca357f02bb6b3e677a9ee34359b2b2d51"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "ac07ae64535b4c7d4fdf396fd6ecf4c1728b74fb172317b7952190157ee9987b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a67a4acea2119eb91ec4467a35cdd3bbbd0907adb54df7b02f27c236232565cd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a67a4acea2119eb91ec4467a35cdd3bbbd0907adb54df7b02f27c236232565cd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a67a4acea2119eb91ec4467a35cdd3bbbd0907adb54df7b02f27c236232565cd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d5baab990412e107cfb42c879a7e1f45586e74058e5127b101ba3a14e978df9a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b934396687887b88129cd57bf0e5fa533176becb3648e00ed5253085063ca105"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = %W[
      -X github.com/janosmiko/lfk/internal/version.Version=#{version}
      -X github.com/janosmiko/lfk/internal/version.BuildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
    generate_completions_from_executable(bin/"lfk", shell_parameter_format: :cobra)
  end

  test do
    # This program is TUI-only
    assert_match version.to_s, shell_output("#{bin}/lfk version")
  end
end
