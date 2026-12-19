class Aqua < Formula
  desc "Declarative CLI Version manager"
  homepage "https://aquaproj.github.io/"
  url "https://github.com/aquaproj/aqua/archive/refs/tags/v2.66.6.tar.gz"
  sha256 "a28c26fbcf08369e87b5c75aa4ea2f9835f71b03fda60ccfb953799ee001e111"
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
    manifest_sha256 "838b4e3f15fb0c7b5c70e740fd4308a5763913f9168662bf1c86ac5c0c785689"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ec8db62f32bd3cc3f044ca9c5cbdde80078fe950dbe2212d0ae5870ca81ddb61"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ec8db62f32bd3cc3f044ca9c5cbdde80078fe950dbe2212d0ae5870ca81ddb61"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ec8db62f32bd3cc3f044ca9c5cbdde80078fe950dbe2212d0ae5870ca81ddb61"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d45fe56c600a0e3aa5d0c2d1624a76d5ddb2271fbfcd38cb03c8b8f10d373666"
    sha256 cellar: :any,                 x86_64_linux:      "2e97285df34f231483f0c58eccd6fa1dd6fe4d05e557392182c8db7c4726ea5a"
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
