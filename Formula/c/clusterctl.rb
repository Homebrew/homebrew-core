class Clusterctl < Formula
  desc "Home for the Cluster Management API work, a subproject of sig-cluster-lifecycle"
  homepage "https://cluster-api.sigs.k8s.io"
  url "https://github.com/kubernetes-sigs/cluster-api/archive/refs/tags/v1.15.0.tar.gz"
  sha256 "4055a8b9ea3eda95937950df048a9f27f061a79d720e1205e2903d4ac1869235"
  license "Apache-2.0"
  head "https://github.com/kubernetes-sigs/cluster-api.git", branch: "main"

  # Upstream creates releases on GitHub for the two most recent major/minor
  # versions (e.g., 0.3.x, 0.4.x), so the "latest" release can be incorrect. We
  # don't check the Git tags for this project because a version may not be
  # considered released until the GitHub release is created.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "7e5f860a8d894ed84f515aa54e3f5f801b2e7316b2b70ac87b4d44ee1d3e620d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9b67f86ed2f1606256fc4f53cd4ffee58b3c58436f07d50b6f7c4c0b65d754aa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c4f5b9a270378bdb9f8adbdf2141a34954f58b86cf3e8867c492ae8da06321a1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6abfea935e2e798b1a485b7aa621cbc82f6c17031e4b03cd841d096250743a6e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3c308edd622c4df6a2531669437daf5434a1a0ed4bd2b0f212f32e11e88747a4"
    sha256 cellar: :any,                 x86_64_linux:      "8ce428340c8eab238dc88f5d1784701803c59bc11e552309bb514623a1bbb4e7"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X sigs.k8s.io/cluster-api/version.gitMajor=#{version.major}
      -X sigs.k8s.io/cluster-api/version.gitMinor=#{version.minor}
      -X sigs.k8s.io/cluster-api/version.gitVersion=v#{version}
      -X sigs.k8s.io/cluster-api/version.gitCommit=#{tap.user}
      -X sigs.k8s.io/cluster-api/version.gitTreeState=clean
      -X sigs.k8s.io/cluster-api/version.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/clusterctl"

    generate_completions_from_executable(bin/"clusterctl", "completion")
  end

  test do
    output = shell_output("KUBECONFIG=/homebrew.config  #{bin}/clusterctl init --infrastructure docker 2>&1", 1)
    assert_match "clusterctl requires either a valid kubeconfig or in cluster config to connect to " \
                 "the management cluster", output
  end
end
