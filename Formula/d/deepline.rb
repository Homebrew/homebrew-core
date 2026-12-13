class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.93.tgz"
  sha256 "09f292d872a40dee8820a59997426a3dcb6984d3c2df6a117f6e1928a18b5d5b"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "610d05bb326c6c318f70fdfc32d6f41396a62d95062538b1133075599a4ad44c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9603a3fd1abaf2449eb067e5791b7b5adac4be224b14adc9017e33e3989a0afd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9603a3fd1abaf2449eb067e5791b7b5adac4be224b14adc9017e33e3989a0afd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9603a3fd1abaf2449eb067e5791b7b5adac4be224b14adc9017e33e3989a0afd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f2963a8e25ab6ef6b66c7485336041ebbec42e412d49fd73cb3b4a6f242916aa"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "64479b4a7f21ed8fe0989719f2091dc9fee9ac304ec5a1da13cd182520b20ece"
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
