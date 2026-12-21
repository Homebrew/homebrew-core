class Cdk8s < Formula
  desc "Define k8s native apps and abstractions using object-oriented programming"
  homepage "https://cdk8s.io/"
  url "https://registry.npmjs.org/cdk8s-cli/-/cdk8s-cli-2.207.98.tgz"
  sha256 "f6d9842f2a66f0f2c004658ab6813203409d7ef4c8b6f9789b4f2a4b11010ba4"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "b519caa274ef7202244855237ec14395981b21aaf4d7274d2d126a67f8831301"
    sha256 cellar: :any_skip_relocation, all: "4ac5a306ab916dde54aec41b1f97ec46d7866119868a05af01e3c17f926dc375"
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
