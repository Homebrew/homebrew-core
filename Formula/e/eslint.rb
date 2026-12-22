class Eslint < Formula
  desc "AST-based pattern checker for JavaScript"
  homepage "https://eslint.org"
  url "https://registry.npmjs.org/eslint/-/eslint-10.17.0.tgz"
  sha256 "a162884e80353f0a7931c38b55885104700a563b90e9d0994c00a9e7c4067248"
  license "MIT"
  head "https://github.com/eslint/eslint.git", branch: "main"

  bottle do
    manifest_sha256 "ff0c57e26194acc2ebaa03014854d86b6e86bafa7dc50f25c07e3ff822134d8a"
    sha256 cellar: :any_skip_relocation, all: "9c11452daa3b383b0863678ab2b8bd41c9e99cd4be6a028c992de08d93cd32ff"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    # https://eslint.org/docs/latest/use/configure/configuration-files#configuration-file
    (testpath/"eslint.config.js").write("{}") # minimal config
    (testpath/"syntax-error.js").write("{}}")

    # https://eslint.org/docs/user-guide/command-line-interface#exit-codes
    output = shell_output("#{bin}/eslint syntax-error.js", 1)
    assert_match "Unexpected token }", output
  end
end
