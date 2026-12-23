class Lfk < Formula
  desc "Terminal user interface for navigating and managing Kubernetes clusters"
  homepage "https://github.com/janosmiko/lfk"
  url "https://github.com/janosmiko/lfk/archive/refs/tags/v0.19.30.tar.gz"
  sha256 "e0c9d1634ba0aa10d52f1694e4347f45f9b766a94d0508662a2b4ed06ae5d1e5"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "6ece301fc651a7935dba868f3ad72fd014baf899627af1644d854735c3d4005b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "43cd9cb61d75e4c8a6dc372272881e6fabab193030eb3bf09d32f85778a91a81"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "43cd9cb61d75e4c8a6dc372272881e6fabab193030eb3bf09d32f85778a91a81"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "43cd9cb61d75e4c8a6dc372272881e6fabab193030eb3bf09d32f85778a91a81"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e18cd135c7d6ad2d2ae8905a4f3f54ab90c204dbe5734eeaf4d53a6c719c842f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "1ce8c16c15e40074c4f67a1347b554ed123e7f5b65288aa87a5e1671d75754ee"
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
