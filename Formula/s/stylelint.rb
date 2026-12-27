class Stylelint < Formula
  desc "Modern CSS linter"
  homepage "https://stylelint.io/"
  url "https://registry.npmjs.org/stylelint/-/stylelint-18.3.0.tgz"
  sha256 "31ec57d28c439af369e20e997dc72834b7ada4e9d1b9e15d2ea8c1c335ca510a"
  license "MIT"

  bottle do
    manifest_sha256 "f831c8e2d3b7292a9eb46b2e91cbb63234799b0fc995e2c381729a1cf5e2ca7d"
    sha256 cellar: :any_skip_relocation, all: "0cbb51a78f26b6f4e4f34f68ffc03c45137f8b32930d2a797d02aa633334d458"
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
