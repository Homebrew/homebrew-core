class Cdk8s < Formula
  desc "Define k8s native apps and abstractions using object-oriented programming"
  homepage "https://cdk8s.io/"
  url "https://registry.npmjs.org/cdk8s-cli/-/cdk8s-cli-2.207.98.tgz"
  sha256 "f6d9842f2a66f0f2c004658ab6813203409d7ef4c8b6f9789b4f2a4b11010ba4"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "c6f73fdc70dba3c1b2fc8e9fbe328142504f08d9a971f80ffb7e57349134a4af"
    sha256 cellar: :any_skip_relocation, all: "02f585d841249b85d216db5a4d133811847a49591d24eb1bd15494585eb919a6"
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
