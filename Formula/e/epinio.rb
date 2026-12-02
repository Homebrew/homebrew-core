class Epinio < Formula
  desc "CLI for Epinio, the Application Development Engine for Kubernetes"
  homepage "https://epinio.io/"
  url "https://github.com/epinio/epinio/archive/refs/tags/v1.14.4.tar.gz"
  sha256 "0b6a5506c84077fd9fa39e812e171622a2273beea3af9d1b693cb4247646a1b6"
  license "Apache-2.0"

  # Upstream creates a stable version tag ahead of release but a version isn't
  # considered released until they create the GitHub release.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "cdb7c93cb4683e27cf7b02a30a59959bf6767e143aff5d77541c63c013a9b3fb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2a348747f0cc148ccb2f51a91595a1a311b27a0b576912033377e513893a1116"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "84b7a380de7393c897c538d5e109ad216449fba2b16ab6ba3bc6fe8bad16666b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c072f0cb5c696c8c3ba61b9cf9abd742cc9d2344f5859f9a7a544c691b3a6424"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e42357baa4cb07ff1cc134a56e1ac0993a1194e388051f9ccdb15e63d638fba3"
    sha256 cellar: :any,                 x86_64_linux:      "33f94a2d26d3a00655fd057341180cca3c89111218571ea0ffa08e71c42a7c93"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X github.com/epinio/epinio/internal/version.Version=v#{version}")

    generate_completions_from_executable(bin/"epinio", shell_parameter_format: :cobra)
  end

  test do
    output = shell_output("#{bin}/epinio version 2>&1")
    assert_match "Epinio Version: v#{version}", output

    output = shell_output("#{bin}/epinio settings show 2>&1")
    assert_match "Show Settings", output
  end
end
