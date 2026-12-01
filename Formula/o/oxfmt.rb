class Oxfmt < Formula
  desc "High-performance formatting tool for JavaScript and TypeScript"
  homepage "https://oxc.rs/"
  url "https://registry.npmjs.org/oxfmt/-/oxfmt-0.81.0.tgz"
  sha256 "3ccd84cfc53c5769bed9c6bf6bf85276d1d04750ad736da8b452b2c12c898142"
  license "MIT"

  bottle do
    manifest_sha256 "e06f6107100125770195ff71ae666718e517db78fc27085265ce64aabf434627"
    sha256 cellar: :any,                 arm64_golden_gate: "a4040f6821be616a0ff2f2738fccf00d2fffc57987f8cdf54eedcc3cec6886f1"
    sha256 cellar: :any,                 arm64_tahoe:       "a4040f6821be616a0ff2f2738fccf00d2fffc57987f8cdf54eedcc3cec6886f1"
    sha256 cellar: :any,                 arm64_sequoia:     "a4040f6821be616a0ff2f2738fccf00d2fffc57987f8cdf54eedcc3cec6886f1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dd8ca6ec857e02e4f369d397b1b714497dd30a785bf2f7484ac4f8807dad2d63"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3ade729e6e349e4e2e8125d3d430e37deb5cad23bcbf35eeb54c46d919f8ec34"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    (testpath/"test.js").write("const arr = [1,2];")
    system bin/"oxfmt", "test.js"
    assert_equal "const arr = [1, 2];\n", (testpath/"test.js").read
  end
end
