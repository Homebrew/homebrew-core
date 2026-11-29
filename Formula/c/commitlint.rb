class Commitlint < Formula
  desc "Lint commit messages according to a commit convention"
  homepage "https://commitlint.js.org/#/"
  url "https://registry.npmjs.org/commitlint/-/commitlint-21.3.0.tgz"
  sha256 "69577795a45180b3c39edffb84f3a5b3bcffdc9c10287d7ef04fcf11ef447823"
  license "MIT"

  bottle do
    manifest_sha256 "a004e385457667da4c50b20d71f4aaf36e98f877a286e78d737e5f53ad984832"
    sha256 cellar: :any_skip_relocation, all: "7f18d69515a6ae99c5f6f4729ccbdec7d30078bb2a27df60b41579dd27dc8dd1"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Remove comment to build :all bottle
    node_modules = libexec/"lib/node_modules/commitlint/node_modules"
    inreplace node_modules/"global-directory/index.js", "/opt/homebrew", "HOMEBREW_PREFIX"
  end

  test do
    (testpath/"commitlint.config.js").write <<~JS
      module.exports = {
          rules: {
            'type-enum': [2, 'always', ['foo']],
          },
        };
    JS
    assert_match version.to_s, shell_output("#{bin}/commitlint --version")
    assert_empty pipe_output(bin/"commitlint", "foo: message")
  end
end
