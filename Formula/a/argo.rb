class Argo < Formula
  desc "Get stuff done with container-native workflows for Kubernetes"
  homepage "https://argoproj.io"
  url "https://github.com/argoproj/argo-workflows.git",
      tag:      "v4.1.8",
      revision: "f35309420c4c81033e1c3eb8c28aa9a18d42d973"
  license "Apache-2.0"
  head "https://github.com/argoproj/argo-workflows.git", branch: "main"

  bottle do
    manifest_sha256 "90740e164f834666d832cc2c9e57578aedaa82d6cdf17e8078dfe1e1a4934be8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c13ae3d4dcc654856a1a03c35f40f8940bf17e8f91be89158cce3071b3d34c44"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "11cb21370015a0be19c966bf5d9292e621c4cb9fd27a1bbfbe268fc2005ccc99"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "983a2d785b3e8729d93582d1a69f7e19d1089ba2a452f2954f88e15b2a32e8c6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "514654075df01a42957306525dcff8d1a1d208f03ebbbda24d0b49bad3f3a16d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ee0bda3258c9e9f56123a5bb604278eb28a2a99b3ec0900d2de4bf96fa2cf53a"
  end

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "yarn" => :build

  deny_network_access!

  def fetch
    # Run targets that need network access to fetch Go modules
    ENV["GOPATH"] = buildpath/"go"
    system "make", "#{buildpath}/go/bin/openapi-gen",
                   "vendor/modules.txt",
                   "pkg/apis/workflow/v1alpha1/zz_generated.deepcopy.go"
    system "yarn", "install", "--cwd=ui", "--immutable"
  end

  def install
    ENV["GOPATH"] = buildpath/"go"
    system "make", "dist/argo"
    bin.install "dist/argo"

    generate_completions_from_executable(bin/"argo", "completion")
  end

  test do
    assert_match "argo: v#{version}", shell_output("#{bin}/argo version")

    # argo consumes the Kubernetes configuration with the `--kubeconfig` flag
    # Since it is an empty file we expect it to be invalid
    touch testpath/"kubeconfig"
    assert_match "invalid configuration",
      shell_output("#{bin}/argo lint --kubeconfig ./kubeconfig ./kubeconfig 2>&1", 1)
  end
end
