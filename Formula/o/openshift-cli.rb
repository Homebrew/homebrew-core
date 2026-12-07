class OpenshiftCli < Formula
  desc "OpenShift command-line interface tools"
  homepage "https://www.openshift.com/"
  url "https://mirror.openshift.com/pub/openshift-v4/clients/ocp/5.0.3/openshift-client-src.tar.gz"
  # This project employs synchronized versioning so the sha256 may not change on version bumps
  sha256 "6acdaff67c91809f3b6bcd79d60b1c9cc658454b1ffd94420af47891e067763d"
  license "Apache-2.0"
  head "https://github.com/openshift/oc.git", shallow: false, branch: "main"

  livecheck do
    url "https://mirror.openshift.com/pub/openshift-v4/clients/ocp/stable/"
    regex(/href=.*?openshift-client-mac-(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "f439b6605847113fc39c8f227cc1b6ebf150dfe8f756c35399bddaf1e3346901"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b15ed1338f0316ab25f24d15f180b60447574a982f4907ba78db7f7ac1e1c267"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8d2317b7cb988d046958e65741aacc233d613d3a957b7de9a3840ae4c11acd8e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2b310e7614e2d8ea4ac14ba5efd708d82ef024ef517f46f9956d2f2e23668443"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "be0ee9580c9a55fe16799fd3f1eb7f35f5b2a1ec9945236a682d4ddabe5a7ffa"
    sha256 cellar: :any,                 x86_64_linux:      "adc6856fe37bc1c3b5c01da1076ee377833a0164324420d8bf05322ffbfc5096"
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
