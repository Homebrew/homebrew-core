class Depot < Formula
  desc "Build your Docker images in the cloud"
  homepage "https://depot.dev/"
  url "https://github.com/depot/cli/archive/refs/tags/v2.103.35.tar.gz"
  sha256 "8ed14819f8ac89b5d1873865942d7d2a3b1088108062b5aedf947705889b359d"
  license "MIT"
  head "https://github.com/depot/cli.git", branch: "main"

  # Upstream sometimes creates a tag with a stable version format but does not
  # create a release on GitHub.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b62a8d933c3c5b2c2bdcbf0c09c8f02c407bfe48e0380e82c2a02086d9cb4983"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e7a591575c662d6d757b5751aef0da62b2bb22eabccba4be71f485306b6b18b7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e7a591575c662d6d757b5751aef0da62b2bb22eabccba4be71f485306b6b18b7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e7a591575c662d6d757b5751aef0da62b2bb22eabccba4be71f485306b6b18b7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3fcb10beb0dd3d66b5bbd63d889ae23a48a65efb2437cf2b2fa14b80934f713c"
    sha256 cellar: :any,                 x86_64_linux:      "7a950b525a8619bd8e216e5ffd3afcd2bcebe22c37fd469d5d8f6f3945aa6315"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/depot/cli/internal/build.Version=#{version}
      -X github.com/depot/cli/internal/build.Date=#{time.iso8601}
      -X github.com/depot/cli/internal/build.SentryEnvironment=release
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/depot"

    generate_completions_from_executable(bin/"depot", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/depot --version")
    output = shell_output("#{bin}/depot list builds 2>&1", 1)
    assert_match "unknown project ID", output
  end
end
