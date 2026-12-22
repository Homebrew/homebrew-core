class OpenshiftCli < Formula
  desc "OpenShift command-line interface tools"
  homepage "https://www.openshift.com/"
  url "https://mirror.openshift.com/pub/openshift-v4/clients/ocp/5.0.5/openshift-client-src.tar.gz"
  # This project employs synchronized versioning so the sha256 may not change on version bumps
  sha256 "856e523435f5e9336a5ea1015c31650d52c757fe9f525e2cc516c5655e8a5084"
  license "Apache-2.0"
  head "https://github.com/openshift/oc.git", shallow: false, branch: "main"

  livecheck do
    url "https://mirror.openshift.com/pub/openshift-v4/clients/ocp/stable/"
    regex(/href=.*?openshift-client-mac-(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "56d5053b067856b94e6b48803a45f7c4e3f8a0654a6a000db1743e47caee5b36"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "82eba3e2b60b44d87de9d4f91ebfbe2b877bd44a85d5111166605030a22a2254"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4a26b40e2f947c5ac1990d8218d8b41fc38014b6e165d6f08d868bdad1d4c834"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d23e2accbcefc847459226a922500f82760130f65d22bead7684c824bde6226f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8ece0b1614dab4c81ed026959193b661f4f89a5218c3320bcb1304ef110fa3c0"
    sha256 cellar: :any,                 x86_64_linux:      "9e329519bbe99eeabbad31a38dd227ab65d99763a6b5bc815b795cfee6830908"
  end

  depends_on "go" => :build
  uses_from_macos "krb5"

  # `test do` block connects to api.openshift.com
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    arch = Hardware::CPU.intel? ? "amd64" : Hardware::CPU.arch.to_s
    os = OS.kernel_name.downcase
    revision = if build.head?
      Utils.git_head
    else
      Pathname.pwd.basename.to_s.delete_prefix("oc-")
    end

    # See https://github.com/Homebrew/brew/issues/14763
    ENV.O0 if OS.linux?

    system "make", "cross-build-#{os}-#{arch}", "OS_GIT_VERSION=#{version}", "SOURCE_GIT_COMMIT=#{revision}", "SHELL=/bin/bash"
    bin.install "_output/bin/#{os}_#{arch}/oc"
    generate_completions_from_executable(bin/"oc", shell_parameter_format: :cobra)
  end

  test do
    # Grab version details from built client
    version_raw = shell_output("#{bin}/oc version --client --output=json")
    version_json = JSON.parse(version_raw)

    # Ensure that we had a clean build tree
    assert_equal "clean", version_json["clientVersion"]["gitTreeState"]

    # Verify the built artifact matches the formula
    assert_match version_json["clientVersion"]["gitVersion"], "v#{version}"

    # Get remote release details
    # TODO: Restore the semantic version lookup once `oc` resolves versions beyond 4.x from the update graph
    # release_raw = shell_output("#{bin}/oc adm release info #{version} --output=json")
    release_image = "quay.io/openshift-release-dev/ocp-release:#{version}-x86_64"
    release_raw = shell_output("#{bin}/oc adm release info #{release_image} --output=json")
    release_json = JSON.parse(release_raw)

    # Verify the formula matches the release data for the version
    assert_match version_json["clientVersion"]["gitCommit"],
      release_json["references"]["spec"]["tags"].find { |tag|
        tag["name"]=="cli"
      } ["annotations"]["io.openshift.build.commit.id"]

    # Test that we can generate and write a kubeconfig
    (testpath/"kubeconfig").write ""
    system "KUBECONFIG=#{testpath}/kubeconfig #{bin}/oc config set-context foo 2>&1"
    assert_match "foo", shell_output("KUBECONFIG=#{testpath}/kubeconfig #{bin}/oc config get-contexts -o name")
  end
end
