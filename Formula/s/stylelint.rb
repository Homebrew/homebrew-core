class Stylelint < Formula
  desc "Modern CSS linter"
  homepage "https://stylelint.io/"
  url "https://registry.npmjs.org/stylelint/-/stylelint-18.2.0.tgz"
  sha256 "3db58fafe9dda8152e06097c3cc25059fe0bea49fdbefd31d09ac8bb6d144b77"
  license "MIT"

  bottle do
    manifest_sha256 "f0a3dbb016b40d8437f47ef31f47b7ba184329922a9c6cbe09019cdf1c98ca4e"
    sha256 cellar: :any_skip_relocation, all: "621be63eaa1d9165cbca04be8e3e21b433929ae8edf2fd30a1ef88b7e42e803d"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    (testpath/".stylelintrc").write <<~JSON
      {
        "rules": {
          "block-no-empty": true
        }
      }
    JSON

    (testpath/"test.css").write <<~CSS
      a {
      }
    CSS

    output = shell_output("#{bin}/stylelint test.css 2>&1", 2)
    assert_match "Empty block", output

    assert_match version.to_s, shell_output("#{bin}/stylelint --version")
  end
end
