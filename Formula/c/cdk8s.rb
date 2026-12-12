class Cdk8s < Formula
  desc "Define k8s native apps and abstractions using object-oriented programming"
  homepage "https://cdk8s.io/"
  url "https://registry.npmjs.org/cdk8s-cli/-/cdk8s-cli-2.207.93.tgz"
  sha256 "191e31137201668e3de1a475f11810c4564e67712ff593165db5fba3ffeff12f"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "aa4aded44b94589922b0aed8b9977e7c9e2c408cf63573c220190e0378f7f468"
    sha256 cellar: :any_skip_relocation, all: "a133127dbe42330a8b336e0dc9736c0277469251de90c9cf9b222f852fbae9c0"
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
