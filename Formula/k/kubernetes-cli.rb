class KubernetesCli < Formula
  desc "Kubernetes command-line interface"
  homepage "https://kubernetes.io/docs/reference/kubectl/"
  url "https://github.com/kubernetes/kubernetes.git",
      tag:      "v1.38.0",
      revision: "bc998a1c03da86cbfa27d4904077a94ac827033f"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/kubernetes/kubernetes.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ea3a502eb6c6f8872ae4a5767771360a4784411e0aaa3bed2b495c64552c48ff"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2d2c224239d0b49450a06ccb6566a86f7b090310a486dd48f9e002e007ef6b4e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2d2c224239d0b49450a06ccb6566a86f7b090310a486dd48f9e002e007ef6b4e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2d2c224239d0b49450a06ccb6566a86f7b090310a486dd48f9e002e007ef6b4e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5821fdc02fb9ba4fec3dc6265a5d620e81c62f06453e5db7d877f5a018c3427d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "9454a5b08987c89b2bf042c7532396ff58a332ac95981c44d408cf330430b608"
  end

  depends_on "go" => :build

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
