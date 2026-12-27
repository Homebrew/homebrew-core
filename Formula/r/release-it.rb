class ReleaseIt < Formula
  desc "Generic CLI tool to automate versioning and package publishing related tasks"
  homepage "https://github.com/release-it/release-it"
  url "https://registry.npmjs.org/release-it/-/release-it-21.3.0.tgz"
  sha256 "9f7cb1edbd20fe6a52c311cc40a76ecce8f900a990084613784de3a0374ed226"
  license "MIT"

  livecheck do
    url :homepage
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "53898ddce2c778e09c7c93fc76cc9f61030fe31500ac65f7edfe71746bd66f17"
    sha256 cellar: :any_skip_relocation, all: "7751b9f663cdcff83d4c8b82bb0b55a43b2609d105ca5c9dc65bbad52c66f3ee"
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
