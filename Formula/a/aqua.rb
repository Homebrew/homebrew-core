class Aqua < Formula
  desc "Declarative CLI Version manager"
  homepage "https://aquaproj.github.io/"
  url "https://github.com/aquaproj/aqua/archive/refs/tags/v2.66.4.tar.gz"
  sha256 "6a313f58c14c22e3533ee807203d57585b68e149e8b4bf99bdb173277dd164e9"
  license "MIT"
  head "https://github.com/aquaproj/aqua.git", branch: "main"

  # Upstream creates releases that use a stable tag (e.g., `v1.2.3`) but are
  # labeled as "pre-release" on GitHub before the version is released, so it's
  # necessary to use the `GithubLatest` strategy.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "54b5418e1670d2d50ad60d18fb2b8679ab36f34975fa9368394d78b0ab4fdee4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9df09f3f643552c184d0e20886a6ac24ecb230468de6ad452d24f600956c2da9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9df09f3f643552c184d0e20886a6ac24ecb230468de6ad452d24f600956c2da9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9df09f3f643552c184d0e20886a6ac24ecb230468de6ad452d24f600956c2da9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6d8d72d1892e6b18ed99b806e3e7ee397fe80a288e8f1a6569e8cce15f30c9e6"
    sha256 cellar: :any,                 x86_64_linux:      "ef1ffb203f947e8ba8fbbcf7a09c0fcbc334470ed632139c85610da17b02d8d1"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd/aqua"

    generate_completions_from_executable(bin/"aqua", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aqua --version")

    system bin/"aqua", "init"
    assert_match "depName=aquaproj/aqua-registry", (testpath/"aqua.yaml").read
  end
end
