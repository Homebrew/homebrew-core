class Cdk8s < Formula
  desc "Define k8s native apps and abstractions using object-oriented programming"
  homepage "https://cdk8s.io/"
  url "https://registry.npmjs.org/cdk8s-cli/-/cdk8s-cli-2.207.104.tgz"
  sha256 "5dd95d909b46516aa3fd175f310b5adc3f6d26eb28680eb93f5e06f810d51930"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "73e59c0de40ecc8ba7b4d6b2bf3b314c0acc0718c4b30e098644f36ac017e2fe"
    sha256 cellar: :any_skip_relocation, all: "0c544a3e4730c2459efea99a94ce2e1d5d4d852259a3b053000182983a918e69"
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
