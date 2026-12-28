class Clusterctl < Formula
  desc "Home for the Cluster Management API work, a subproject of sig-cluster-lifecycle"
  homepage "https://cluster-api.sigs.k8s.io"
  url "https://github.com/kubernetes-sigs/cluster-api/archive/refs/tags/v1.15.1.tar.gz"
  sha256 "09c3ab6173c5c881ecad705126c3762b689af9fa2374d6465929922db8ad0dbb"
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
    manifest_sha256 "476cec31c7cd8dc937bd56ba1e132a786dd49152084b2dc0ddeb7948ceaca16e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8bbd77b863180913cfdef3e3b5802cca1e0efe6714bdd18d471042066fef3121"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "af7501284808507439cb9422c7c52fc727d5efc879299a095cc066e71f63774d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4ab81f256786095c43a20970c7b8a6b2fc2fceb44d995957151c6fd767be3597"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6465880e884492a162b2bc654bc3add8e155fbc940562242ad40b7ca5904c931"
    sha256 cellar: :any,                 x86_64_linux:      "35369250a030d2ee25550d806401e7f903d827b854f107eccc74fbbb07adca4e"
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
