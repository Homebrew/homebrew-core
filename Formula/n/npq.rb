class Npq < Formula
  desc "Audit npm packages before you install them"
  homepage "https://github.com/lirantal/npq"
  url "https://registry.npmjs.org/npq/-/npq-3.27.10.tgz"
  sha256 "a2f598e177ea26d56ec01cbf20c0f3a74b64337863aecd8c5ff2751f76cd5bb3"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "ac91626d0ac2db1681d57b4bca7c344bf80c0aa3ca8730ac5336ac1ed8e8ed28"
    sha256 cellar: :any_skip_relocation, all: "80eed28ed1030f1c8c4d96c1d291c5e516a6100f211067ca907ff47c739b2c80"
  end

  depends_on "node"

  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/npq --version")

    output = shell_output("#{bin}/npq install npq@3.5.3 --dry-run", 1)
    assert_match "Package Health - Detected an old package", output
  end
end
