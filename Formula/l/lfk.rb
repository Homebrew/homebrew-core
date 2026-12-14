class Lfk < Formula
  desc "Terminal user interface for navigating and managing Kubernetes clusters"
  homepage "https://github.com/janosmiko/lfk"
  url "https://github.com/janosmiko/lfk/archive/refs/tags/v0.19.25.tar.gz"
  sha256 "a1cc6a903482a9d2f6ef313eed73ef737349f8dbba344977d3d9363d1f3f4c75"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "2bae704637ff204097785745191ef386dcfb1097a071abc81892e134af29b14d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "084df5ff1f7b7632876a0f4484bbebb4bb23baedee6b93d7d2b41f1e38235cf4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "084df5ff1f7b7632876a0f4484bbebb4bb23baedee6b93d7d2b41f1e38235cf4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "084df5ff1f7b7632876a0f4484bbebb4bb23baedee6b93d7d2b41f1e38235cf4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f6b7ff4005fccb4bb249473e106570d1f41b5ee21cb724a7313c1f222cc05eff"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "90b8edb711256f65c06f58cb9f5869cf222a2381c2fee58c20f1593e28d93e1d"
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
