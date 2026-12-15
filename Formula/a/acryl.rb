class Acryl < Formula
  desc "Build agentic apps from plugins: ACRYL Control Center and its launcher"
  homepage "https://acryl.dev"
  url "https://registry.npmjs.org/acryl/-/acryl-0.4.2.tgz"
  sha256 "d22441ac8dc4379aabe3c03fffc4fc97fb58c3f13430f32ece1699ee9a835633"
  license "MIT"

  bottle do
    manifest_sha256 "4d167d78b8c107d988de3b89830193308b2c3e4c406ceafbd6a699fcde5ebb47"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c4e12baa0882f11aa9c47e9f81e351a7fc61431abd5765115fd0cb7ce6d41dad"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c4e12baa0882f11aa9c47e9f81e351a7fc61431abd5765115fd0cb7ce6d41dad"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c4e12baa0882f11aa9c47e9f81e351a7fc61431abd5765115fd0cb7ce6d41dad"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "740b5bc6772721ccda5057c88e03aefac37007118abe6f860224eb2ee2092393"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "740b5bc6772721ccda5057c88e03aefac37007118abe6f860224eb2ee2092393"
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
