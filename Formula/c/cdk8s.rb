class Cdk8s < Formula
  desc "Define k8s native apps and abstractions using object-oriented programming"
  homepage "https://cdk8s.io/"
  url "https://registry.npmjs.org/cdk8s-cli/-/cdk8s-cli-2.207.90.tgz"
  sha256 "be8afdae23eeb500c16ffce9bffd6af568f882dabebf7d382255a242ab98344a"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "812908334b2d128a235e37de28e8be91a078cc81be9c8f5ade001b53eff90ceb"
    sha256 cellar: :any_skip_relocation, all: "1a81df248980ae6a17188a2c5740a9da142e579ac46a860345e3f6c0de5b2d6d"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    output = shell_output("#{bin}/cdk8s init python-app 2>&1", 1)
    assert_match "Initializing a project from the python-app template", output
  end
end
