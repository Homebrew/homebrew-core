class Mockery < Formula
  desc "Mock code autogenerator for Golang"
  homepage "https://vektra.github.io/mockery/"
  url "https://github.com/vektra/mockery/archive/refs/tags/v3.10.0.tar.gz"
  sha256 "43d63f2382030f65ef781fd262bf10ffdbd845d32d47259d5d05fc8b46d3b36e"
  license "BSD-3-Clause"
  head "https://github.com/vektra/mockery.git", branch: "v3"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "2f253586b10e29490018fb151466cefbc3280352a5b3a4c0459f1168b171c45b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7dcdfaba291aaa8744bb7348bdc6542c14ca9d5be40be7564496d00997af4d58"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7dcdfaba291aaa8744bb7348bdc6542c14ca9d5be40be7564496d00997af4d58"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7dcdfaba291aaa8744bb7348bdc6542c14ca9d5be40be7564496d00997af4d58"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9c2dfedb1fd3e63e0b0e2a7b47c66d967c1c86dc7fb5e7e9432cced6bd38e7d0"
    sha256 cellar: :any,                 x86_64_linux:      "f167b795dad3a278defa73cddc554b350246f4f57086bdd90935bd81bac1f34e"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/vektra/mockery/v#{version.major}/internal/logging.SemVer=v#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"mockery", shell_parameter_format: :cobra)
  end

  test do
    (testpath/".mockery.yaml").write <<~YAML
      packages:
        github.com/vektra/mockery/v2/pkg:
          interfaces:
            TypesPackage:
    YAML
    output = shell_output("#{bin}/mockery 2>&1", 1)
    assert_match "Starting mockery", output
    assert_match "version=v#{version}", output
  end
end
