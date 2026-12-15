class Lfk < Formula
  desc "Terminal user interface for navigating and managing Kubernetes clusters"
  homepage "https://github.com/janosmiko/lfk"
  url "https://github.com/janosmiko/lfk/archive/refs/tags/v0.19.26.tar.gz"
  sha256 "ca12ab0240e0e98f05abc17a3be9681cb9fca0438ee2336f455cfeb666a48630"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "d332968cad8f2fe3c5e5373b782ec39a17349e2d1befe53043fef71ac1dd6d6c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "92f97c0d7053eeaa34281dbc5ae60cfc4033e37c33eec6d796ff69921001e1e1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "92f97c0d7053eeaa34281dbc5ae60cfc4033e37c33eec6d796ff69921001e1e1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "92f97c0d7053eeaa34281dbc5ae60cfc4033e37c33eec6d796ff69921001e1e1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f6a9f18fa37cdfc3487e709ba7bee7e36cfb3731c20ed6a879de6a81d7d4e810"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "418634e7975c116894cb1d69714aed83daa90a558ad7a71fcc46a24d2b6eb2d2"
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
