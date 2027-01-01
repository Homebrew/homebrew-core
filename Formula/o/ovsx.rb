class Ovsx < Formula
  desc "Command-line interface for Eclipse Open VSX"
  homepage "https://www.npmjs.com/package/ovsx"
  url "https://registry.npmjs.org/ovsx/-/ovsx-1.5.1.tgz"
  sha256 "b561a633d6b936154f390257777adfd697aaf3585714ff0378630772c002ca76"
  license "EPL-2.0"

  bottle do
    manifest_sha256 "d0b5134e1f6a87238a296b314ed5a9e692bc89514f4c62f69ca8e94879d29650"
    sha256 cellar: :any, arm64_golden_gate: "ff53fbbe289adf7b1c7aa2155e87cfd701f8eff87749d3f216c41d0d4a90da11"
    sha256 cellar: :any, arm64_tahoe:       "ff53fbbe289adf7b1c7aa2155e87cfd701f8eff87749d3f216c41d0d4a90da11"
    sha256 cellar: :any, arm64_sequoia:     "ff53fbbe289adf7b1c7aa2155e87cfd701f8eff87749d3f216c41d0d4a90da11"
    sha256 cellar: :any, arm64_linux:       "f974ca963b8186f4550f073060bc70afedbfc6fbe5612189a09593d795657a8d"
    sha256 cellar: :any, x86_64_linux:      "897b8f5b35fb6d4f31eb0fcf48632c2744781a269dc76416fc533fc4547f06c9"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    error = shell_output("#{bin}/ovsx verify-pat 2>&1", 1)
    assert_match "Unable to read the namespace's name", error
  end
end
