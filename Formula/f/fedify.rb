class Fedify < Formula
  desc "CLI toolchain for Fedify"
  homepage "https://fedify.dev/cli"
  url "https://registry.npmjs.org/@fedify/cli/-/cli-2.4.6.tgz"
  sha256 "4ebc535523b48ae964f017fece11eb6b921b15c4aa790841bafaac1bbae30181"
  license "MIT"
  head "https://github.com/fedify-dev/fedify.git", branch: "main"

  bottle do
    manifest_sha256 "96588904573e1f8affc899ed03af549944acd11044b7426eafa5669cd049d805"
    sha256 cellar: :any_skip_relocation, all: "8eee8edc7f404afffc540db759531ab35e84144298b80c4be931488ff8342005"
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
