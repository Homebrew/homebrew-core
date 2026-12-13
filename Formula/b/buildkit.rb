class Buildkit < Formula
  desc "Concurrent, cache-efficient, and Dockerfile-agnostic builder toolkit"
  homepage "https://github.com/moby/buildkit"
  url "https://github.com/moby/buildkit/archive/refs/tags/v0.35.2.tar.gz"
  sha256 "7912de3a25c79658ce09e48fdc54da27b46d4c118b7d1290b90c0b2e6b932c45"
  license "Apache-2.0"
  head "https://github.com/moby/buildkit.git", branch: "master"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "04784c328d6ae0a98e562bc3e2b9aa1e2c9391af16b31e667700149848e7c588"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "775860feefe0570ac9e63bfb7ca4997267a11db5f2d7afa39729222dc48a02be"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "775860feefe0570ac9e63bfb7ca4997267a11db5f2d7afa39729222dc48a02be"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "775860feefe0570ac9e63bfb7ca4997267a11db5f2d7afa39729222dc48a02be"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9a8d63a3cb0e471fcecefc56fadbb121ade0bc73c76fd8e7eace9cda83fe4e4e"
    sha256 cellar: :any,                 x86_64_linux:      "798c87e37f68914b9bcdfb1f663d88ed44f766540e24cf38933b1e8bb823fba7"
  end

  depends_on "go" => :build

  deny_network_access!

  def install
    revision = build.head? ? Utils.git_short_head : tap.user
    ldflags = %W[
      -X github.com/moby/buildkit/version.Version=#{version}
      -X github.com/moby/buildkit/version.Revision=#{revision}
      -X github.com/moby/buildkit/version.Package=github.com/moby/buildkit
    ]

    system "go", "build", "-mod=vendor", *std_go_args(ldflags:, output: bin/"buildctl"), "./cmd/buildctl"

    doc.install Dir["docs/*.md"]
  end

  def caveats
    on_linux do
      <<~EOS
        The daemon component is provided in a separate formula:
          brew install buildkitd
      EOS
    end
  end

  test do
    assert_match "make sure buildkitd is running",
      shell_output("#{bin}/buildctl --addr unix://dev/null --timeout 0 du 2>&1", 1)

    assert_match version.to_s, shell_output("#{bin}/buildctl --version")
  end
end
