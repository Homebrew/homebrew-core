class Quicktype < Formula
  desc "Generate types and converters from JSON, Schema, and GraphQL"
  homepage "https://app.quicktype.io"
  url "https://registry.npmjs.org/quicktype/-/quicktype-26.1.0.tgz"
  sha256 "e5746b19eff431f74984527feda03d6a098fff5ef958147830b0bdd173d84768"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "1bd9f654a6be82e85d0977e07080c686713b0d8a1a22a1d9812cc48994d18eb2"
    sha256 cellar: :any_skip_relocation, all: "da10a7feb739d25064c04c1c83edf5702ba4eacd5290592d27d6373570a5dcd2"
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
