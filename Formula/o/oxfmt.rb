class Oxfmt < Formula
  desc "High-performance formatting tool for JavaScript and TypeScript"
  homepage "https://oxc.rs/"
  url "https://registry.npmjs.org/oxfmt/-/oxfmt-0.83.0.tgz"
  sha256 "382e44aa0bda4a43bad05cde8cc70fa0a1277059571327437ccaa40624bea533"
  license "MIT"

  bottle do
    manifest_sha256 "92b0af075d52caba76325cedd47f0813192f6c0cd45c8d59b9c9d495ccd9992b"
    sha256 cellar: :any,                 arm64_golden_gate: "a55ccde549de787919bfc193c1e106c62a8611d6620751d7ff6fda150171f9af"
    sha256 cellar: :any,                 arm64_tahoe:       "a55ccde549de787919bfc193c1e106c62a8611d6620751d7ff6fda150171f9af"
    sha256 cellar: :any,                 arm64_sequoia:     "a55ccde549de787919bfc193c1e106c62a8611d6620751d7ff6fda150171f9af"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "eef0340ffe10a58906d86dcf89bcf36f6fb702b71e6326d965b620994bc4b35a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "10d8cd4c933fb6210420b87a66646e43561ad5ee6bf1f1b7f960470204925653"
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
