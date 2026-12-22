class Depot < Formula
  desc "Build your Docker images in the cloud"
  homepage "https://depot.dev/"
  url "https://github.com/depot/cli/archive/refs/tags/v2.103.54.tar.gz"
  sha256 "ff7ef30cfa8138f7137c254fa2d2e324f6ce9ae4fd24320c699f109c6fdf60f5"
  license "MIT"
  head "https://github.com/depot/cli.git", branch: "main"

  # Upstream sometimes creates a tag with a stable version format but does not
  # create a release on GitHub.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "efe9134bdde96ae061db1760e794264fa9ea92676d29f37ad02a811a6c90b2ba"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8ed36d048918faad616b62fbbe2f0f39706e3d9e490491a4ed7c9baa2f3b67ac"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8ed36d048918faad616b62fbbe2f0f39706e3d9e490491a4ed7c9baa2f3b67ac"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8ed36d048918faad616b62fbbe2f0f39706e3d9e490491a4ed7c9baa2f3b67ac"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fb96a0deb9938b59916e71aee704d600cc5c24a7dfa76f30600b6bc2383a04df"
    sha256 cellar: :any,                 x86_64_linux:      "33960de7532c93e6985d7ee6b3ef4d9e1163788d67fa52f7efaa8d9b882a4a4a"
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
