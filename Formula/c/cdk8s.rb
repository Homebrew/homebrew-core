class Cdk8s < Formula
  desc "Define k8s native apps and abstractions using object-oriented programming"
  homepage "https://cdk8s.io/"
  url "https://registry.npmjs.org/cdk8s-cli/-/cdk8s-cli-2.207.105.tgz"
  sha256 "a2776396319b22dd0122d6619ce2f2c746d26a42fcab21152d86641c9b6d7164"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "e9e317c8b1a14aa6ca4dca72d8262f08fa07af519cfed1472d42bf948a1ccc12"
    sha256 cellar: :any_skip_relocation, all: "8bb0d996fa858bd154e80d4704975bbe7da97f0012425cbc5ce79e4b15bc01f3"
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
