class Cdk8s < Formula
  desc "Define k8s native apps and abstractions using object-oriented programming"
  homepage "https://cdk8s.io/"
  url "https://registry.npmjs.org/cdk8s-cli/-/cdk8s-cli-2.207.92.tgz"
  sha256 "c47c0f44bf6d1c68fce50d1342df117916bd1abc4dff64666ba57865e11ca734"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "63048387360baf02f6c2923d2178845bbc599b8884888fd72406c50e46abd8c8"
    sha256 cellar: :any_skip_relocation, all: "31081bb1f2895060bbba84da546968fbdc184db90141bcb2bf185cff5f772a7c"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: Dir.mktmpdir)
  end

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    output = shell_output("#{bin}/cdk8s init python-app 2>&1", 1)
    assert_match "Initializing a project from the python-app template", output
  end
end
