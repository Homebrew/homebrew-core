class Npq < Formula
  desc "Audit npm packages before you install them"
  homepage "https://github.com/lirantal/npq"
  url "https://registry.npmjs.org/npq/-/npq-3.27.10.tgz"
  sha256 "a2f598e177ea26d56ec01cbf20c0f3a74b64337863aecd8c5ff2751f76cd5bb3"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "64379b2ee223361561111f835cc760f2099ee16a1a1e8ada635e46da1c8435e4"
    sha256 cellar: :any_skip_relocation, all: "39c89d3f4066b9228e3a9dca8b015d1cd5a7ddf224e65a3e7861f69241a02c37"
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
