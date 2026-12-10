class Commitlint < Formula
  desc "Lint commit messages according to a commit convention"
  homepage "https://commitlint.js.org/#/"
  url "https://registry.npmjs.org/commitlint/-/commitlint-21.3.0.tgz"
  sha256 "69577795a45180b3c39edffb84f3a5b3bcffdc9c10287d7ef04fcf11ef447823"
  license "MIT"

  bottle do
    manifest_sha256 "15e804e06d2c804d047ecdfd4d34dd79bcf0deb79ba399bf2f45524abca1df9e"
    sha256 cellar: :any_skip_relocation, all: "16ab178bfccf5ab5f1dae80e7449003bf2e65365753f4e49e944003283c85cf9"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: Dir.mktmpdir)
  end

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
