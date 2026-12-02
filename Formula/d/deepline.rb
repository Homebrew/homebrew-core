class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.3.574.tgz"
  sha256 "74f212372571944912a51068b47aa0d065502d1d456902aea786ddc923ed1e4a"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "7b8e08798977fa5004da66554ef18ba556a03968f96066cd62adb0bdbe62b49f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "45d00f07ef9bf45a0d6f1ccbcc50892381bbe45a5b664663ada888773c48410e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "45d00f07ef9bf45a0d6f1ccbcc50892381bbe45a5b664663ada888773c48410e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "45d00f07ef9bf45a0d6f1ccbcc50892381bbe45a5b664663ada888773c48410e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0eaa75e4ab031dac8e3e8df0cab05def68a2f2fd928090eaddd32752aa4518c2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "18c655c3a538fbb4137d0b49eea6397c6e9011c0aa4348af1db5c860d7fa74ae"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match '"status": "not connected"',
      shell_output("#{bin}/deepline auth status --auth-scope folder --json")
  end
end
