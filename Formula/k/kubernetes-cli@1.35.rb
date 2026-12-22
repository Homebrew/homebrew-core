class KubernetesCliAT135 < Formula
  desc "Kubernetes command-line interface"
  homepage "https://kubernetes.io/docs/reference/kubectl/"
  url "https://github.com/kubernetes/kubernetes.git",
      tag:      "v1.35.12",
      revision: "5648fbb1c7169bc349a9a355d8d8421a8c5f5d6c"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(1\.35(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ef74c3beaa6962a33b5050083b15547f65c2984b01c988a9ccc188aad24a8905"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "707231fe3cd11f1576cfa8148fe65757786c1d6817f142cb7b02fa6e9aada204"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7d29e86fafe50e063f76347577b24d5eb9c807a92a10ec81687222f12846e5b4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "07023b3d0b7aee8a9481d56091714c563ff5742b820923522c76702d95add231"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "222552e7428d9af7a0bb4a74629462edae5fd2ef33c3869494d2db8424f1502c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "bf71b5fb3c02a6166cce3bc6510aed504872f834db5ac19643f3a0b6cbfa5c99"
  end

  keg_only :versioned_formula

  # https://kubernetes.io/releases/patch-releases/#1-35
  disable! date: "2027-02-28", because: :deprecated_upstream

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
