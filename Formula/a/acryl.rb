class Acryl < Formula
  desc "Build agentic apps from plugins: ACRYL Control Center and its launcher"
  homepage "https://acryl.dev"
  url "https://registry.npmjs.org/acryl/-/acryl-0.4.1.tgz"
  sha256 "87ec19670ce89916ef2c4076775e6e970b548f7d4b53623ca6d2df62998f196e"
  license "MIT"

  bottle do
    manifest_sha256 "bb799fbc270a1e323c37f6a5e5296b6cb556412d76ef5198add61b5353afbd46"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d44554eab023a38a84a6f1e379bcd22de4880772b8b3e8e9fbb65e38027b4d46"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d44554eab023a38a84a6f1e379bcd22de4880772b8b3e8e9fbb65e38027b4d46"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d44554eab023a38a84a6f1e379bcd22de4880772b8b3e8e9fbb65e38027b4d46"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9cc6528ce686c18e77d138c164fe19946b872984eb5f71fd011bc1f1bac9e789"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "9cc6528ce686c18e77d138c164fe19946b872984eb5f71fd011bc1f1bac9e789"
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
