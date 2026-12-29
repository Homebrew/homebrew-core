class Acryl < Formula
  desc "Build agentic apps from plugins: ACRYL Control Center and its launcher"
  homepage "https://acryl.dev"
  url "https://registry.npmjs.org/acryl/-/acryl-0.4.5.tgz"
  sha256 "1a9db634316ccc000f7028681b228b51fe538d17f5faa3cded19a3af4f0d3680"
  license "MIT"

  bottle do
    manifest_sha256 "59f6a5938686b514f3ca630b99194088a9cf0d706c2caa2caf24e796e0da76a0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "09be6cb8fa653e952d3950625340f152c993f4512d60cec0f11240e84dc10f2c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "09be6cb8fa653e952d3950625340f152c993f4512d60cec0f11240e84dc10f2c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "09be6cb8fa653e952d3950625340f152c993f4512d60cec0f11240e84dc10f2c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a6df0ab4e9a147f441c884cce545d49c13930b2bc72852c809f6a50cee673d9a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a6df0ab4e9a147f441c884cce545d49c13930b2bc72852c809f6a50cee673d9a"
  end

  depends_on "node"

  deny_network_access!

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Build an `:all` bottle
    inreplace libexec/"lib/node_modules/acryl/launcher.js", "/opt/homebrew", HOMEBREW_PREFIX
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
