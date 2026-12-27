class Taze < Formula
  desc "Modern cli tool that keeps your deps fresh"
  homepage "https://github.com/antfu-collective/taze"
  url "https://registry.npmjs.org/taze/-/taze-21.4.0.tgz"
  sha256 "127d017051e1ad7722bdbb92cef53f143b86db505b5f64ae8a1e84392ce2b90a"
  license "MIT"
  head "https://github.com/antfu-collective/taze.git", branch: "main"

  bottle do
    manifest_sha256 "3946a41e879e424437e9f31ea3e83f87d247fee2690614d1bc9f9cfe9e6f4997"
    sha256 cellar: :any_skip_relocation, all: "c8af67a0dba4b2920b611e5490aa577e1390b006b8e6e528dae8ced4350a4b54"
  end

  depends_on "node"

  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/taze --version")

    (testpath/"package.json").write <<~JSON
      {
        "name": "brewtest",
        "version": "1.0.0",
        "dependencies": {
          "homebrew-nonexistent": "1.1.0"
        }
      }
    JSON

    output = shell_output("#{bin}/taze 2>&1")
    assert_match "Failed to fetch package \"homebrew-nonexistent\"", output
  end
end
