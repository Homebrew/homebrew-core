class Quicktype < Formula
  desc "Generate types and converters from JSON, Schema, and GraphQL"
  homepage "https://app.quicktype.io"
  url "https://registry.npmjs.org/quicktype/-/quicktype-26.1.1.tgz"
  sha256 "b49bdc257263679a553de29a436318ff116b510a5a46fc79b8faf565a2600b16"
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
