class Fedify < Formula
  desc "CLI toolchain for Fedify"
  homepage "https://fedify.dev/cli"
  url "https://registry.npmjs.org/@fedify/cli/-/cli-2.4.7.tgz"
  sha256 "6196f26bad7502be8579baa6dc9891f8e1117d394129a7139b67bd80179dcb31"
  license "MIT"
  head "https://github.com/fedify-dev/fedify.git", branch: "main"

  bottle do
    manifest_sha256 "d1911f8a13a39f75269fcdf0b7dae2680b2337c0aa84ea1f91a7b8f01800e166"
    sha256 cellar: :any_skip_relocation, all: "1aa2e0d112fdfe6f98817306afe63edb8304a7c0e19d82ca708c85f39fe1572c"
  end

  depends_on "node"

  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
    generate_completions_from_executable(bin/"fedify", "completions")
  end

  test do
    assert_match version.to_s, shell_output("NO_COLOR=1 #{bin}/fedify --version")

    json = shell_output "#{bin}/fedify lookup -e @homebrew@fosstodon.org"
    actor = JSON.parse(json)
    assert_equal "https://fosstodon.org/users/homebrew", actor.first["@id"]
  end
end
