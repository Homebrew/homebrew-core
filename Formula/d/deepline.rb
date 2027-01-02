class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.251.tgz"
  sha256 "49a0243e459bbd91965c822c8057a39e8e1cb83321c1dd5fafe748ee579eb2b4"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "9b8216029ef9c6b85a6927bcb4c8ea5d72e9f72802b55793b4110bf084384b6f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d3e5116125d1c671317d7b9c11b3d828be9d9a139b1fb606886256bd3cdcf022"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d3e5116125d1c671317d7b9c11b3d828be9d9a139b1fb606886256bd3cdcf022"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d3e5116125d1c671317d7b9c11b3d828be9d9a139b1fb606886256bd3cdcf022"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "04cb2a85d9da0d2aa44470edf2a2b724d86c60235c61e6ba4c09ee03ff0bb04c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "52b90250c81dfe335fc8445966568d68de796aabab2cb7b43c482305a2c2a055"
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
