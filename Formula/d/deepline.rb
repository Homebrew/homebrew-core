class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.112.tgz"
  sha256 "a5b7a6b1e585422ce778e8689ad35abdc06e3ca4430eb6c05c3aa4b8669b24d5"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "2b65414783953f03f88b4647ed8808f94536ceae0dc2daf45eb8f8aea43dd618"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f98df0bc0dae8780ad3eb1608b9ebcf39b6af8f5cc79252b4d109d6398a4d8f6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f98df0bc0dae8780ad3eb1608b9ebcf39b6af8f5cc79252b4d109d6398a4d8f6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f98df0bc0dae8780ad3eb1608b9ebcf39b6af8f5cc79252b4d109d6398a4d8f6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "81f44dfb91a0ffc5a845fec297ebe6159d4470477c04f1bd2c5705c8a8326f0f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d36fc6aaf9bf09f2f02060fb0d60265e849838b9fcea9ea95bbdfb842f33b57c"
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
