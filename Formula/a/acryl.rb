class Acryl < Formula
  desc "Build agentic apps from plugins: ACRYL Control Center and its launcher"
  homepage "https://acryl.dev"
  url "https://registry.npmjs.org/acryl/-/acryl-0.4.0.tgz"
  sha256 "97a98ea2f7eb61c8e9e9eda1a9d8748e5031d0ada7bc59a1e3816df45124ca35"
  license "MIT"

  bottle do
    manifest_sha256 "b0f928068e89be206b2c64494ebd2d0315467b77356c1a5fbd43c5a621505a5d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1b374b2e4893c9948bb1003da91820650c702eb7d89953c455d4a5280827e9d0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1b374b2e4893c9948bb1003da91820650c702eb7d89953c455d4a5280827e9d0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1b374b2e4893c9948bb1003da91820650c702eb7d89953c455d4a5280827e9d0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6509a401268e142dcf19104757411b8f8a3a9e3637efa8daf6a6df14072ad26b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6509a401268e142dcf19104757411b8f8a3a9e3637efa8daf6a6df14072ad26b"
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
