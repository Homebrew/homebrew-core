class Quicktype < Formula
  desc "Generate types and converters from JSON, Schema, and GraphQL"
  homepage "https://app.quicktype.io"
  url "https://registry.npmjs.org/quicktype/-/quicktype-27.0.0.tgz"
  sha256 "34f8504f7e12bbc1f5068404b8bdf58d47d7418086b6b76ed26238f9740593a8"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "b67d11da43d2aeef5f976568dd3c22639e8c96cea149a5a0b6902515b5096c0c"
    sha256 cellar: :any_skip_relocation, all: "65835a00b4e94bbfaf1a6f56569fc49f1ee5cdbcc28bb8e84374d536a350eb28"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    (testpath/"sample.json").write <<~JSON
      {
        "i": [0, 1],
        "s": "quicktype"
      }
    JSON
    output = shell_output("#{bin}/quicktype --lang typescript --src sample.json")
    assert_match "i: number[];", output
    assert_match "s: string;", output
  end
end
