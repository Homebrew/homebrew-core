class Acryl < Formula
  desc "Build agentic apps from plugins: ACRYL Control Center and its launcher"
  homepage "https://acryl.dev"
  url "https://registry.npmjs.org/acryl/-/acryl-0.4.3.tgz"
  sha256 "80212e6b0ac37e6c7ce8f35aebe48f0274fb76af6adf1a0fc5e5c7f8781a2676"
  license "MIT"

  bottle do
    manifest_sha256 "561775342a43162087ca1ff7ccd30f61bd0eef6daa428f7818b33aa8d5ff4928"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7a4438a2fe6bde4f55b57d39215b0d2015b25c4a7dd2babb2b97ef72f12d9f76"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7a4438a2fe6bde4f55b57d39215b0d2015b25c4a7dd2babb2b97ef72f12d9f76"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7a4438a2fe6bde4f55b57d39215b0d2015b25c4a7dd2babb2b97ef72f12d9f76"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "403181c685bf82b5da1b03fdb31ba001b6d594de1f01ebdffca020ca82a0b5e4"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "403181c685bf82b5da1b03fdb31ba001b6d594de1f01ebdffca020ca82a0b5e4"
  end

  depends_on "node"

  deny_network_access!

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/acryl --version")

    # The app list starts empty, takes an app folder (one with a blend.yaml) and lists it with its Blend id.
    assert_match "No apps yet", shell_output("#{bin}/acryl apps")
    (testpath/"myapp/blend.yaml").write <<~YAML
      apiVersion: blends.acryl.dev/v1alpha1
      kind: Blueprint
      metadata:
        id: brew.test
        name: Brew Test
        version: 0.1.0
    YAML
    assert_match "Added myapp", shell_output("#{bin}/acryl apps add #{testpath}/myapp")
    assert_match(/myapp\s+ready\s+brew\.test/, shell_output("#{bin}/acryl apps"))
    assert_path_exists testpath/".acryl/control-center-apps.json"
  end
end
