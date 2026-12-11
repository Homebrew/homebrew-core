class KubernetesCli < Formula
  desc "Kubernetes command-line interface"
  homepage "https://kubernetes.io/docs/reference/kubectl/"
  url "https://github.com/kubernetes/kubernetes.git",
      tag:      "v1.37.4",
      revision: "f1f5c455cad34a306c94bf844cc68f5feb1ee861"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/kubernetes/kubernetes.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1fa3151db289458d77111bfe071bdc56e8a09163995080cd1f4bec7aa0d0199c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cc86065c7c2a9d7fed36b161eafbf3c99ad7c86ffca5ae7354fd665fbfbe43eb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7f5c59f20623202bc6005de7063bdf1f98e92e963f0357f5bd838a9bdc416430"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "369138211707694ac9ae7b8910b97ee887033032f2ad32110820b4880a034645"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b3deba7c6bee07a25d92e4bc4298619abbad1d9228c2f2f76353ffee77d6e1cc"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "fd7edd3d525e90a550df3fa54c5a6234c68e5bea8fc124b0c2878c1749c15460"
  end

  # TODO: unpin go@1.26 when Go 1.27's ML-DSA ClientHello no longer gets reset by TLS middleboxes
  # Upstream also builds v1.37 with Go 1.26
  # ref: https://github.com/golang/go/issues/81199
  depends_on "go@1.26" => :build

  on_macos do
    depends_on "bash" => :build
    depends_on "coreutils" => :build
  end

  # Go dependencies are vendored
  deny_network_access!

  def install
    ENV.prepend_path "PATH", formula_opt_libexec("coreutils")/"gnubin" if OS.mac? # needs GNU date
    ENV["FORCE_HOST_GO"] = "1"
    system "make", "WHAT=cmd/kubectl"
    bin.install "_output/bin/kubectl"

    generate_completions_from_executable(bin/"kubectl", shell_parameter_format: :cobra)

    # Install man pages
    # Leave this step for the end as this dirties the git tree
    system "hack/update-generated-docs.sh"
    man1.install Dir["docs/man/man1/*.1"]
  end

  test do
    run_output = shell_output("#{bin}/kubectl 2>&1")
    assert_match "kubectl controls the Kubernetes cluster manager.", run_output

    version_output = shell_output("#{bin}/kubectl version --client --output=yaml 2>&1")
    assert_match "gitTreeState: clean", version_output
    assert_match stable.specs[:revision].to_s, version_output
  end
end
