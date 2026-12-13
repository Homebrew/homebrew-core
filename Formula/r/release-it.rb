class ReleaseIt < Formula
  desc "Generic CLI tool to automate versioning and package publishing related tasks"
  homepage "https://github.com/release-it/release-it"
  url "https://registry.npmjs.org/release-it/-/release-it-21.2.0.tgz"
  sha256 "26f1b6e2d1e2743148f4d90077951800a0d06fb2bf92107c348ab37a46b82da5"
  license "MIT"

  livecheck do
    url :homepage
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "c8fda4de7992a6e69e604bf50d03eab76b6c0b21288726c09ecf12b69a790dd3"
    sha256 cellar: :any_skip_relocation, all: "e2cf0412c6bd1325fe7a32f8ccdc82c92080dd34d52ce0e4fa26a3770d42b991"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/release-it -v")
    (testpath/".release-it.json").write("{\"foo\": \"bar\"}")
    (testpath/"package.json").write("{\"name\":\"test-pkg\",\"version\":\"1.0.0\"}")
    assert_match(/Let's release test-pkg.+\(1\.0\.0\.\.\.1\.0\.1\).+Empty changelog.+Done \(in \d+s\.\)/m,
      shell_output("#{bin}/release-it --npm.skipChecks --no-npm.publish --ci"))
    assert_match "1.0.1", (testpath/"package.json").read
  end
end
