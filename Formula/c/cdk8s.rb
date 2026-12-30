class Cdk8s < Formula
  desc "Define k8s native apps and abstractions using object-oriented programming"
  homepage "https://cdk8s.io/"
  url "https://registry.npmjs.org/cdk8s-cli/-/cdk8s-cli-2.207.106.tgz"
  sha256 "08735da947ba816fbb4f714ce1de25a4697b1ddc19bdddc476e6e1a89811216d"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "8cc544f8cd441af916df427f48fa45f3e0040485436969b0f64d8e5857f7a57e"
    sha256 cellar: :any_skip_relocation, all: "d69af04dd25c5da279e57fd4411a1593eea65dfd52114cac8bdb39d9a51ff8ae"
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
