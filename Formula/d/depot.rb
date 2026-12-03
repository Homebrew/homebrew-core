class Depot < Formula
  desc "Build your Docker images in the cloud"
  homepage "https://depot.dev/"
  url "https://github.com/depot/cli/archive/refs/tags/v2.103.34.tar.gz"
  sha256 "7842de2e0091555105c3440483132da50d7f75ac4422fa721e41381c975345fd"
  license "MIT"
  head "https://github.com/depot/cli.git", branch: "main"

  # Upstream sometimes creates a tag with a stable version format but does not
  # create a release on GitHub.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "ebe2e919a5b2edb296dbaab62711137365448194bc64fb717088bd462bf5e605"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f2cd6055b5b3004bf0f7fe495274c2584241d7fdd7d201e99ad286c6df402713"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f2cd6055b5b3004bf0f7fe495274c2584241d7fdd7d201e99ad286c6df402713"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f2cd6055b5b3004bf0f7fe495274c2584241d7fdd7d201e99ad286c6df402713"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b937db240d0a5e441db12dd2ecc967f3ec8479ee19930761467e964331dab467"
    sha256 cellar: :any,                 x86_64_linux:      "aa656794cc3bef83fa7df4e3feabfddc8b2f5a6036a866422db5e4008b2e7f0b"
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
