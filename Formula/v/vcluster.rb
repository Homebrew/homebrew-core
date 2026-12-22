class Vcluster < Formula
  desc "Creates fully functional virtual k8s cluster inside host k8s cluster's namespace"
  homepage "https://www.vcluster.com"
  url "https://github.com/loft-sh/vcluster/archive/refs/tags/v0.38.1.tar.gz"
  sha256 "f53d3b06f880aa1650e87a0cc2bda1c3deb44d3b347bd89509893fcb69594d33"
  license "Apache-2.0"
  head "https://github.com/loft-sh/vcluster.git", branch: "main"

  # Upstream creates releases that use a stable tag (e.g., `v1.2.3`) but are
  # labeled as "pre-release" on GitHub before the version is released, so it's
  # necessary to use the `GithubLatest` strategy.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "d08edfdd6919a4aaad37ccc08e3ec8294b1bdf398416a90f235a7310c7b5ff21"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ae3a151035323d7f63f96ee40ca0765fa85fc647b77732827bbd50818abc2e53"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "63ae1cf37d12bc3f390b072b4792c765aee01f358f5dfa3fc8b7cf6412ef1f02"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "14a25ea74be89a96cee8c44d8dac26ac4f1261faf93e572f34b09ca65111955c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "939c801fbe1f16e48f2df73b86f0fc9cd5f397e9e9526d6ddd0bcf622fd7640d"
    sha256 cellar: :any,                 x86_64_linux:      "0423a3d422a55e5e164cf642a14a0c1b3ed0ed51c5a2002baa76fc242ed99f29"
  end

  depends_on "go" => :build
  depends_on "helm"
  depends_on "kubernetes-cli"

  deny_network_access!

  def fetch
    # `go generate` downloads the disposable email domains blocklist
    system "go", "generate", "./..."
  end

  def install
    system "go", "build", "-mod", "vendor", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/vclusterctl"

    generate_completions_from_executable(bin/"vcluster", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vcluster version")

    output = shell_output("#{bin}/vcluster create vcluster -n vcluster --create-namespace 2>&1", 1)
    assert_match "try setting KUBERNETES_MASTER environment variable", output
  end
end
