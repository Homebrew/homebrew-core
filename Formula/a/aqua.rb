class Aqua < Formula
  desc "Declarative CLI Version manager"
  homepage "https://aquaproj.github.io/"
  url "https://github.com/aquaproj/aqua/archive/refs/tags/v2.66.7.tar.gz"
  sha256 "2641787035be12d9989cbd99d5abf187e1701a3fa0ee8fcbc02de49fc916781a"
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
    manifest_sha256 "ab8c14d90a28d1e478e8e2fbfb971c474c63cbad5ba610ed7bcb6c9866c61746"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7b521473dcc6d9ae757b2dcfe545303da4cb8612ff7ff523b581f05d9befd279"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7b521473dcc6d9ae757b2dcfe545303da4cb8612ff7ff523b581f05d9befd279"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7b521473dcc6d9ae757b2dcfe545303da4cb8612ff7ff523b581f05d9befd279"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b1ec776ef4f5e844d1a9c897455e86dde1fc47fdc5dea96262a36611dd62c3a0"
    sha256 cellar: :any,                 x86_64_linux:      "049615643e5b762677b17c81494dd9f82b55ff57e8b08a5c1ae853203d3d621c"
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
