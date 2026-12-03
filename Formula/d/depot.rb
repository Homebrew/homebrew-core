class Depot < Formula
  desc "Build your Docker images in the cloud"
  homepage "https://depot.dev/"
  url "https://github.com/depot/cli/archive/refs/tags/v2.103.36.tar.gz"
  sha256 "d5ff4ce4972e473fbd0af24e775f26ca9b4651445ff3cbdc05c17455cc1aa868"
  license "MIT"
  head "https://github.com/depot/cli.git", branch: "main"

  # Upstream sometimes creates a tag with a stable version format but does not
  # create a release on GitHub.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "ed5aec09a3471d881f2499fd956c2ef3c3cb9a12bcac9b1769c18b39d006b3ae"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "12e125fe59af492b20fa39da87ea64223843774682abe8ae1685c183530144c1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "12e125fe59af492b20fa39da87ea64223843774682abe8ae1685c183530144c1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "12e125fe59af492b20fa39da87ea64223843774682abe8ae1685c183530144c1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c5ecd6140c08369db755e32116af394ce7ed2a12f0719e0f1ddd8d3e5a7887a4"
    sha256 cellar: :any,                 x86_64_linux:      "4465b6cc27f94f75f818c7390a1bacc04368d23e3a752875ebb5b444d537f753"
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
