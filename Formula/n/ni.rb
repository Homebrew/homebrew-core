class Ni < Formula
  desc "Selects the right Node package manager based on lockfiles"
  homepage "https://github.com/antfu-collective/ni"
  url "https://registry.npmjs.org/@antfu/ni/-/ni-30.7.0.tgz"
  sha256 "246e9538f799e04c0ab9860ae00178fd6ac1c31e21a12abbd943a3fc227f1ee9"
  license "MIT"

  bottle do
    manifest_sha256 "42dafabcb634f0f79bdd04e023c519e47e0bcc9dc0b7658a38aa5b710f4385bc"
    sha256 cellar: :any_skip_relocation, all: "e196827403cad357cd10dc4792b4128c96e6563fa3895daededbb4ae74aa89e0"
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
