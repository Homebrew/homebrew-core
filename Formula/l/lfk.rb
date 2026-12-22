class Lfk < Formula
  desc "Terminal user interface for navigating and managing Kubernetes clusters"
  homepage "https://github.com/janosmiko/lfk"
  url "https://github.com/janosmiko/lfk/archive/refs/tags/v0.19.29.tar.gz"
  sha256 "19f435087a90551cbe2368296d6fd9c091ae96a0753e58c28503fedb73ea66b8"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "78d223a2a874e3f36b5d5fe8b869b1ce1c9f961a9f3ab9e55ec9dc33cd9f5b8a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "71663b446fd57af1ebf46f5d334b6028a23b66a0275cadd2cb8fc44da4e24f5d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "71663b446fd57af1ebf46f5d334b6028a23b66a0275cadd2cb8fc44da4e24f5d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "71663b446fd57af1ebf46f5d334b6028a23b66a0275cadd2cb8fc44da4e24f5d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dd22e9d4ab2ec98cc764c0ef85f771611e43c39ff8c8980277aa56af4a953c05"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b6fc4cfacfb5865eee23c915fcaa1fd4f6e8f1ac03388712f06ed7bb043fefce"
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
