class OpenshiftCli < Formula
  desc "OpenShift command-line interface tools"
  homepage "https://www.openshift.com/"
  url "https://mirror.openshift.com/pub/openshift-v4/clients/ocp/5.0.6/openshift-client-src.tar.gz"
  # This project employs synchronized versioning so the sha256 may not change on version bumps
  sha256 "abc8e02c6af3f938c20d2c2ecafe0f8668730777774e99c642c6c5594f78e81e"
  license "Apache-2.0"
  head "https://github.com/openshift/oc.git", shallow: false, branch: "main"

  livecheck do
    url "https://mirror.openshift.com/pub/openshift-v4/clients/ocp/stable/"
    regex(/href=.*?openshift-client-mac-(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "74e98ee3a00ffdbfa0ce04f6a69a6e3b65b7dfb56ef8ccc93fa2ff97b51ebc2b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4a0f5a781ffafc6966d1cfa799cba9c4d795eac8a5cdfea6d937369db1ec2e57"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b4110dff35206d645813ad16862afd47147f32b996c687cfd50dc8b9b7beb80f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "428f88f469ce695a2bc78638ae6f67ec475cd1c1ed73a4e60e7e40c4f25db348"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7e9005fab39c99ca51a37e77ff73a021b7c64a1ce8413f6c1b85b3ecc69009ef"
    sha256 cellar: :any,                 x86_64_linux:      "f673d1e75666cc770885d58529d524b8fe3c70613a833ad5639fa3ce5922cd8d"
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
