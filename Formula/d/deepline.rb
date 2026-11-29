class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.3.561.tgz"
  sha256 "8c2038c1eecd6d6772f08dc86132460a4ad9ce5f5efd4eb276ecf972a7f10a11"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "0f46d4fa6f15421e6d63cdf7b69574a93c59acb16edeb417aa3d09c372b52785"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a1244acbd31fb90cc939d7454aafec3c2b3310a2c2ab1e04e382cfbaaf03baca"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a1244acbd31fb90cc939d7454aafec3c2b3310a2c2ab1e04e382cfbaaf03baca"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a1244acbd31fb90cc939d7454aafec3c2b3310a2c2ab1e04e382cfbaaf03baca"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9837f992f94de2ad292af2542d321d1de4401e3e8a31c2818fa65cd75ec80b02"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0d37d8fb14145ea8137525824735bc1375e5c07470d1dab95266a947dcf5d51c"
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
