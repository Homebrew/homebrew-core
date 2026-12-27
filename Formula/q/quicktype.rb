class Quicktype < Formula
  desc "Generate types and converters from JSON, Schema, and GraphQL"
  homepage "https://app.quicktype.io"
  url "https://registry.npmjs.org/quicktype/-/quicktype-27.0.0.tgz"
  sha256 "34f8504f7e12bbc1f5068404b8bdf58d47d7418086b6b76ed26238f9740593a8"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "881ab879b56021d133a3c50ef9ca3799ce62f2d5e10af1a4d93e0bd03c422355"
    sha256 cellar: :any_skip_relocation, all: "5779deffba7e984b0d2f9aeed47f38c749e64d5305c31e761bc72405f5a2f923"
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
