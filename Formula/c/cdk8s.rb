class Cdk8s < Formula
  desc "Define k8s native apps and abstractions using object-oriented programming"
  homepage "https://cdk8s.io/"
  url "https://registry.npmjs.org/cdk8s-cli/-/cdk8s-cli-2.207.91.tgz"
  sha256 "43541a7659dcc734050183bdd66ef12894afe30cdf3bfd5ea9c27856f7672922"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "a7c8f8565c31e3a10cf1e7e99865bea6d9dbff4894de3697fa06e0f45ffb0d9e"
    sha256 cellar: :any_skip_relocation, all: "4ef623c0c70f64a21d4113f8119ce16d80e858bede772e4af34fdc5280a44b49"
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
