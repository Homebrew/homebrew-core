class OpenshiftCli < Formula
  desc "OpenShift command-line interface tools"
  homepage "https://www.openshift.com/"
  url "https://mirror.openshift.com/pub/openshift-v4/clients/ocp/5.0.4/openshift-client-src.tar.gz"
  # This project employs synchronized versioning so the sha256 may not change on version bumps
  sha256 "6acdaff67c91809f3b6bcd79d60b1c9cc658454b1ffd94420af47891e067763d"
  license "Apache-2.0"
  head "https://github.com/openshift/oc.git", shallow: false, branch: "main"

  livecheck do
    url "https://mirror.openshift.com/pub/openshift-v4/clients/ocp/stable/"
    regex(/href=.*?openshift-client-mac-(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "7b47aa21cd232e709f38d63dfc144d81afb8c761feb6dde00a7ff91a0a6f1cb5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d16f57a0e08ff31179e85967f9c95ad2a7bcea3684e3f16dc78a0111a1e80f33"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b7255c87849fe2e2937a50f6ac5df2589405a2fb362b719385f496675e56d680"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b2cc3408eb37e865c935c65828bfd52af7a941592ea98bc05c66ac9ac14d0f52"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d027a30b49ef1e5044c0fe41796592eb8846937acf4d54dcef0d51cc1079112a"
    sha256 cellar: :any,                 x86_64_linux:      "2ec7c1219502c690dcae03e3d5e6360e86bfc1fca3aff2cede93f159e06c353b"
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
