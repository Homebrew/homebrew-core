class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.71.tgz"
  sha256 "d800060ef7a7787d298679b0caac0dab7cc99cd6be927e7168d2cff1477390d7"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "a750444d057c69a2ea1c060367b5a20a8593de89a505c8c2f265e55912740a02"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ffb4133b6320e7471ef5a9b9a55652cb9bd2248b869869b85a30547f3992bc1d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ffb4133b6320e7471ef5a9b9a55652cb9bd2248b869869b85a30547f3992bc1d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ffb4133b6320e7471ef5a9b9a55652cb9bd2248b869869b85a30547f3992bc1d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5bad63cd865760d768c0f3b397217f386066af39fa913f800e0ad706a420eb89"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f4709ba2aeb0f4d984000a8ce3a330e85aeee44024987a9684478cc5ce49d056"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match '"status": "not connected"',
      shell_output("#{bin}/deepline auth status --auth-scope folder --json")
  end
end
