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
    manifest_sha256 "60c2d09501b1a54c8704f6e60c7816dcb4017c2b96d24e8f6b0b47019d7df22c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8f63e99b73e7b2c40a00f85fda42bb157d824ca430914833393f16c9e38a8593"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8f63e99b73e7b2c40a00f85fda42bb157d824ca430914833393f16c9e38a8593"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8f63e99b73e7b2c40a00f85fda42bb157d824ca430914833393f16c9e38a8593"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d60d65024d67b030f6a774a6796d481d8f447814f2342e92c1e90fadafad6963"
    sha256 cellar: :any,                 x86_64_linux:      "8608641f4c10dde9bfcbd86281e4f42cf36cfda9c7206e3ae0859db0454ac7a5"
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
