class Ni < Formula
  desc "Selects the right Node package manager based on lockfiles"
  homepage "https://github.com/antfu-collective/ni"
  url "https://registry.npmjs.org/@antfu/ni/-/ni-30.6.0.tgz"
  sha256 "239e6b5c626cbb7405d5605e304504534b43c8a7584aeeba9a58e1a55caa1eb0"
  license "MIT"

  bottle do
    manifest_sha256 "1fd5f9f7f5d7c94cdc9ea9ed57a26d9710727099705939840cf7b28b6858a6e8"
    sha256 cellar: :any_skip_relocation, all: "1995b47b6d5180a6870fa3bcf69dcb109780e50c9d7797f47b6d1404aa62d507"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    generate_completions_from_executable(bin/"nr", shell_parameter_format: "--completion-")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ni --version")

    (testpath/"package.json").write <<~JSON
      {
        "name": "fake-package",
        "version": "1.0.0",
        "description": "Fake package for testing",
        "license": "MIT"
      }
    JSON

    (testpath/"package-lock.json").write <<~JSON
      {
        "name": "fake-package",
        "version": "1.0.0",
        "lockfileVersion": 3,
        "packages": {},
        "dependencies": {}
      }
    JSON

    assert_match "up to date, audited 1 package", shell_output(bin/"ni")
  end
end
