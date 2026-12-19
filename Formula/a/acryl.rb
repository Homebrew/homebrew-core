class Acryl < Formula
  desc "Build agentic apps from plugins: ACRYL Control Center and its launcher"
  homepage "https://acryl.dev"
  url "https://registry.npmjs.org/acryl/-/acryl-0.4.4.tgz"
  sha256 "92bfba95dd2ffe24c71e06252f816bb567e2b0c5eab743a5505fb691592d54c4"
  license "MIT"

  bottle do
    manifest_sha256 "d4c4c8e758352e482266ead5e14d00d7c705898e15eab1be0f6ccadbc556c2b5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3ec149d1242833ab2e07989aac151bcdba5ecaf6e7f7669348a55d1c040bfb85"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3ec149d1242833ab2e07989aac151bcdba5ecaf6e7f7669348a55d1c040bfb85"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3ec149d1242833ab2e07989aac151bcdba5ecaf6e7f7669348a55d1c040bfb85"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "242718a6f11eeaaddd8ca589a37a57248ca32f54e4f45b5bb30fa768deea2322"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "242718a6f11eeaaddd8ca589a37a57248ca32f54e4f45b5bb30fa768deea2322"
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
